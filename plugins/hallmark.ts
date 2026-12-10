import { Plugin } from "@opencode/plugin"
import { spawn } from "node:child_process"
import { existsSync } from "node:fs"
import { homedir } from "node:os"
import { dirname, isAbsolute, join, resolve } from "node:path"

/**
 * Hallmark auto-invocation + edit-time Floor lint for OpenCode.
 *
 * 1. A design-intent prompt gets the `hallmark` skill attached automatically,
 *    so its instructions load without the model having to choose them.
 * 2. After write/edit/patch, the upstream Hallmark lint hook runs on Hallmark
 *    HTML/CSS/component files and its findings are appended to the tool result.
 *
 * The upstream hook is unchanged; this plugin only adapts OpenCode's hook
 * events to the Claude-style payload `lint-hook.mjs` expects.
 */

const STRONG =
  /\b(?:web ?sites?|web ?pages?|landing pages?|home ?pages?|one[- ]pagers?|uis?|ux|user interfaces?|front[- ]?end|design systems?|style guides?|mockups?|wireframes?|dashboards?|hero sections?|nav ?bars?|portfolios?|pricing pages?|admin panels?|app screens?|page layouts?)\b/i
const WEAK =
  /\b(?:design|redesign|restyle|re-?style|layout|styling|styles?|css|tailwind|themes?|visual|typography|fonts?|palette|colou?rs?|spacing|buttons?|icons?|components?)\b/i
const ACTION =
  /\b(?:build|create|make|design|redesign|restyle|re-?style|implement|add|develop|improve|fix|update|change|polish|refresh|revamp|rework|craft|prototype|mock ?up)\b/i
const NON_VISUAL =
  /\b(?:database|schema|api|protocol|algorithm|architecture|back[- ]?end|data model|state machine|queue|compiler|parser|migration|server|types?)\b/i

const LINTABLE = /\.(html|css|jsx|tsx|vue|svelte|astro)$/i
const WRITE_TOOLS = new Set(["write", "edit", "patch"])

interface TextBlock {
  type: "text"
  text: string
}

interface FileBlock {
  type: "file"
  uri: string
  mime: string
  name?: string
}

type ContentBlock = TextBlock | FileBlock

interface ToolResult {
  output?: unknown
  content?: string | ReadonlyArray<ContentBlock>
  metadata?: Readonly<Record<string, any>>
}

export function looksLikeDesign(text: string): boolean {
  if (typeof text !== "string" || text.length === 0) return false
  if (STRONG.test(text)) return true
  return WEAK.test(text) && ACTION.test(text) && !NON_VISUAL.test(text)
}

export function pathsFromInput(tool: string, input: unknown): string[] {
  if (!WRITE_TOOLS.has(tool)) return []
  const data = (input ?? {}) as Record<string, unknown>

  if (tool === "patch") {
    const patchText = typeof data.patchText === "string" ? data.patchText : ""
    const paths: string[] = []
    for (const match of patchText.matchAll(/^\*\*\* (?:Add|Update) File: (.+)$/gm)) {
      const path = match[1].trim()
      if (path && LINTABLE.test(path)) paths.push(path)
    }
    return paths
  }

  const path = typeof data.path === "string" ? data.path : typeof data.filePath === "string" ? data.filePath : ""
  return path && LINTABLE.test(path) ? [path] : []
}

export function appendNote(result: ToolResult, note: string): ToolResult {
  const block: TextBlock = { type: "text", text: note }
  if (Array.isArray(result.content)) {
    return { ...result, content: [...result.content, block] }
  }
  if (typeof result.content === "string" && result.content.length > 0) {
    return { ...result, content: [{ type: "text", text: result.content }, block] }
  }
  return { ...result, content: [block] }
}

function contextFromHookOutput(output: string): string {
  if (!output) return ""
  try {
    const parsed = JSON.parse(output)
    const note = parsed?.hookSpecificOutput?.additionalContext
    return typeof note === "string" ? note : ""
  } catch {
    return ""
  }
}

function runLintHook(lintHook: string, filePath: string): Promise<string> {
  return new Promise((resolveOutput) => {
    const child = spawn(process.env.HALLMARK_NODE || "node", [lintHook], { stdio: ["pipe", "pipe", "ignore"] })
    let output = ""
    let settled = false
    let timer: ReturnType<typeof setTimeout> | undefined

    const finish = (value: string) => {
      if (settled) return
      settled = true
      if (timer) clearTimeout(timer)
      resolveOutput(value)
    }

    timer = setTimeout(() => {
      child.kill()
      finish("")
    }, 6500)

    child.stdout.setEncoding("utf8")
    child.stdout.on("data", (chunk: string) => {
      output += chunk
    })
    child.on("error", () => finish(""))
    child.on("close", () => finish(output))
    child.stdin.on("error", () => {})
    child.stdin.end(JSON.stringify({ tool_input: { file_path: filePath } }))
  })
}

const sessionDirectory = async (ctx: any, sessionID: string): Promise<string> => {
  try {
    const session = await ctx.session.get({ sessionID })
    const directory = session?.location?.directory
    if (typeof directory === "string" && directory.length > 0) {
      return directory
    }
  } catch {
    // fall through to the process directory
  }
  return process.cwd()
}

async function resolveSkillDir(ctx: any): Promise<string> {
  const fallback = join(homedir(), ".agents", "skills", "hallmark")
  try {
    const listed: any = await ctx.skill.list()
    const skills = Array.isArray(listed) ? listed : Array.isArray(listed?.skills) ? listed.skills : []
    const hallmark = skills.find((skill: any) => skill?.id === "hallmark")
    if (typeof hallmark?.path === "string" && hallmark.path.length > 0) {
      return dirname(hallmark.path)
    }
  } catch (error) {
    console.warn(`[hallmark] could not read the skill registry: ${String(error)}`)
  }
  return fallback
}

export default Plugin.define({
  id: "hallmark",
  async setup(ctx) {
    const skillDir = await resolveSkillDir(ctx)
    const lintHook = join(skillDir, "scripts", "lint-hook.mjs")
    const lintAvailable = existsSync(lintHook)
    if (lintAvailable) {
      console.log(`[hallmark] ready (skill: ${skillDir}, lint: ${lintHook})`)
    } else {
      console.warn(`[hallmark] lint hook missing at ${lintHook}; auto-invocation still active`)
    }

    await ctx.session.hook("prompt", (event) => {
      if (!looksLikeDesign(event.prompt.text)) return
      const skills = (event.prompt.skills ??= [])
      if (skills.some((attachment) => attachment.id === "hallmark")) return
      skills.push({ id: "hallmark" as any })
      console.log("[hallmark] auto-attached the skill to a design prompt")
    })

    if (!lintAvailable) return

    await ctx.tool.hook("execute.after", async (event) => {
      if (event.status !== "completed") return
      const rawPaths = pathsFromInput(event.tool, event.input)
      if (rawPaths.length === 0) return

      const directory = await sessionDirectory(ctx, event.sessionID)
      for (const rawPath of rawPaths) {
        const filePath = isAbsolute(rawPath) ? rawPath : resolve(directory, rawPath)
        if (!existsSync(filePath)) continue
        try {
          const note = contextFromHookOutput(await runLintHook(lintHook, filePath))
          if (note) {
            event.result = appendNote(event.result, note)
            console.log(`[hallmark] lint findings appended for ${filePath}`)
          }
        } catch (error) {
          console.warn(`[hallmark] lint skipped for ${filePath}: ${String(error)}`)
        }
      }
    })
  },
})
