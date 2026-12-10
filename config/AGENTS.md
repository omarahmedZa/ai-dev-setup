<!-- headroom:rtk-instructions -->
# RTK (Rust Token Killer) - Token-Optimized Commands

When running shell commands, **always prefix with `rtk`**. This reduces context
usage by 60-90% with zero behavior change. If rtk has no filter for a command,
it passes through unchanged — so it is always safe to use.

## Key Commands
```bash
# Git (59-80% savings)
rtk git status          rtk git diff            rtk git log

# Files & Search (60-75% savings)
rtk ls <path>           rtk read <file>         rtk grep <pattern>
rtk find <pattern>      rtk diff <file>

# Test (90-99% savings) — shows failures only
rtk pytest tests/       rtk cargo test          rtk test <cmd>

# Build & Lint (80-90% savings) — shows errors only
rtk tsc                 rtk lint                rtk cargo build
rtk prettier --check    rtk mypy                rtk ruff check

# Analysis (70-90% savings)
rtk err <cmd>           rtk log <file>          rtk json <file>
rtk summary <cmd>       rtk deps                rtk env

# GitHub (26-87% savings)
rtk gh pr view <n>      rtk gh run list         rtk gh issue list

# Infrastructure (85% savings)
rtk docker ps           rtk kubectl get         rtk docker logs <c>

# Package managers (70-90% savings)
rtk pip list            rtk pnpm install        rtk npm run <script>
```

## Rules
- In command chains, prefix each segment: `rtk git add . && rtk git commit -m "msg"`
- For debugging, use raw command without rtk prefix
- `rtk proxy <cmd>` runs command without filtering but tracks usage
<!-- /headroom:rtk-instructions -->

## Delegation policy (delegate lanes)

Delegate proactively — do not wait for me to say "delegate" — when a task is bounded and
reviewable. Lane mapping:

- clear bug with a symptom/repro → lane `bug-fixes`
- writing or updating tests → lane `tests`
- well-scoped feature/refactor, multi-file → lane `implementation`
- hard logic, concurrency, migrations → lane `complex`
- research/exploration spike → lane `research-prototyping`
  (Engineering or Economics topic → override `--model opencode-go/mimo-v2.6-pro`)

Do it inline instead when: the change is trivial (one small edit), the task is ambiguous or
needs design judgment, it's review-only, or it depends on unstated conversation context.

### Brief-first workflow (always, before any dispatch)

1. **Optimize my prompt into a delegation brief** using the block skeleton:
   `<task>`, `<verification_loop>`, `<action_safety>`, `<structured_output_contract>`.
   Add `<completeness_contract>` + `<missing_context_gating>` for debugging work, or
   `<research_mode>` for research work. Include the repo's REAL gate commands, discovered
   from AGENTS.md / Makefile / package.json — never assume them.
2. **Discover what you can yourself.** For everything else, ask me in ONE round only for
   facts you cannot discover: repro steps, intended behavior, what must not change, and
   any constraint a judgment call rests on. Do not invent those facts.
3. **Show me the finished brief** plus the lane and model you intend to use, and wait for my
   approval. Never dispatch before I approve the brief.
4. **After approval**, load the matching `*-delegate` skill and dispatch with `--lane <name>`
   in a fresh session (never `--resume-last` / `--session`). Never let the implementer commit;
   review the diff and land it yourself, then report what landed.

If a premise in an approved brief turns out wrong mid-run, stop the run and re-dispatch a
corrected brief rather than discounting the output afterward.

Lane map: `~/.config/delegate-skills/config.json`

## Elephant-Goldfish Model (EGM)

Use the EGM skills for design briefs and document reviews. The bundle lives at
`~/.config/opencode/egm`; the `/egm-*` commands run the `egm` orchestrator.

- `/egm-brainstorm` → `/egm-draft` → `/egm-review` is the main path.
- A Goldfish review needs fresh reviewer contexts. Dispatch the read-only
  `egm-*` subagents with the `subagent` tool and pass only the task, target,
  standard, and reading list. Never simulate reviewers in the parent context.
- The V2 adapter uses direct dispatch instead of `egm-synthesizer`; the
  orchestrator writes each stage report and preserves every approval gate.
- Use `/egm-drift-report` to compare checked-in docs with code, and
  `/egm-lite` for small revisions or bug fixes.

## Review completion policy
When a reviewer (subagent or external) reports findings, fix every severity — Critical, Important, and Minor — before declaring the task complete. Do not defer Minor items. If a Minor genuinely cannot be fixed safely, state the concrete blocker and get explicit approval to leave it.

## Antialgorithm default

Every open creative choice goes through the `antialgorithm` skill before you commit to a
direction: names, concepts, story, game mechanics, visual style, palette, composition, poster or
page layout, UI structure, slogans, titles, taglines, and marketing copy. Do not wait for the
user to name it. Load it with the `skill` tool (id: `antialgorithm`) and follow its workflow:
name the average first pick, move off it for a reason taken from the project, and use `seed.py`
or `moves.py` when the request is thin.

It sets direction, not execution. Pair it with the relevant craft skill — `hallmark` for UI,
`motionmaxxing` for motion, `pxl-pixel-art` or `klad-pixel` for sprites, and so on. Skip it only
for code identifiers, bug fixes, choices the user has already made, and forms fixed by standing
rules such as READMEs, commit messages, release notes, or license text.

## Hallmark design policy
For any task that creates or changes a visual interface — a website, page, landing page, UI, layout, styling, component, mockup, or prototype — use the `hallmark` skill before writing files. The skill is auto-loaded for design prompts; if it is not, load it with the `skill` tool (id: `hallmark`). Do not wait for the user to name Hallmark. For an existing design, use `/hallmark redesign <path>` or `/hallmark audit <path>`.

Hallmark pages are linted automatically after each write or edit; treat every reported Floor FAIL as something to fix before continuing.

## Creative, 3D & research toolchain

Installed globally in `~/.agents/skills` and wired as MCP servers. Route to these before
hand-rolling an approach:

| Task | Use |
|---|---|
| 3D part, CAD mesh, booleans, GLB/STEP/STL/3MF, product render or blueprint | `sculta` skill + `sculta` MCP (tools `eval`, `inspect`, `tx`, `export`); CLI fallback `npx -y sculta-3d` |
| 3D scene, lighting, path-traced still or MP4 | `build-crucible-scene` and `render-crucible-media` + `crucible` MCP (RTX 3070 GPU backend, 512 MiB) |
| Pixel art, sprites, tiles, sprite sheets, GIFs | `pxl-pixel-art` — Node CLI at `~/.agents/skills/pxl-pixel-art/bin/pxl.js`; `klad-pixel` for craft; `spritecast` for game-ready sprites at a camera angle |
| 2D painting or illustration | `klad` + `klad-drawing` (see klad note below) |
| Motion graphics, launch films, promos, storyboards | `motionmaxxing`; artistic/explainer styles: `huashu-art-motion` (Chinese) |
| UI/product anatomy sheet, redline, dimensional drawing, and its motion film | `dimensional-drawing`, `dimensional-drawing-motion` |
| Open-ended creative choice: name, concept, style, layout, copy | `antialgorithm` — default for every open creative choice; still use `hallmark` for UI execution |
| Deep research, literature review, cited report | `deep-research` skill + `hyperresearch` CLI/MCP |
| Pixel-art Gaussian splats | `~/tools/pixelart-gaussiansplat` — `npm run dev` and open the printed URL |

Constraints and setup facts:

- `sculta`, `crucible`, and `hyperresearch` are MCP servers; their tools are loaded directly.
  Prefer them over re-implementing mesh, 3D-render, or research logic.
- The hyperresearch vault is per-project. The installed `deep-research` skill has an OpenCode
  branch: run `hyperresearch init`, then `hyperresearch research "<request>"`, and use its MCP
  tools for follow-up navigation.
- Crucible uses the RTX 3070 through the NVIDIA Vulkan ICD and the
  `~/.local/bin/chrome-crucible` wrapper (headless ANGLE/Vulkan). Keep `--backend gpu`; the MCP
  server has `VK_ICD_FILENAMES` and `OIDN_DENOISE_PATH` set. Fall back to `--backend cpu` only if
  a Chrome update breaks the hardware path.
- huashu-art-motion needs `uv`, ffmpeg, and Playwright Chromium; motionmaxxing needs Node 22+,
  Python 3, ffmpeg, and Chrome. All of these are installed (Playwright Chromium is cached in
  `~/.cache/ms-playwright`).
- `spritecast` drawing needs `OPENAI_API_KEY`; 3D-guided characters also need `TRIPO_API_KEY`.
  Its venv and browser are set up at `~/.cache/spritecast/venv` (guides and the free trial work now).
  motionmaxxing voice/music needs `ELEVENLABS_API_KEY`. Keys, when present, live in
  `~/.config/opencode/keys.env` (mode 600). Before a skill that needs one, run
  `set -a; . ~/.config/opencode/keys.env; set +a`; if a value is empty, ask the user to fill it.
  Never invent or print keys.
- klad is installed at `~/.local/bin/klad` (CLI + editor + `klad` MCP with 7 tools, v1.0.2); the
  `klad`, `klad-drawing`, and `klad-pixel` skills can call it directly. `klad open <bundle>`
  launches the editor; there is also a desktop entry. Rebuild with `~/tools/klad/build-klad.sh`.
- antialgorithm's core scripts (`seed.py`, `moves.py`) are stdlib-only. Its optional `check.py`
  needs numpy, Pillow, and cairosvg; install them only when that check is requested.

