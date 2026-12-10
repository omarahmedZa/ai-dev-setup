---
description: EGM orchestrator for design briefs, fresh-context reviews, and drift reports
mode: primary
permissions:
  - action: "*"
    resource: "*"
    effect: ask
  - action: read
    resource: "*"
    effect: allow
  - action: read
    resource: "*.env"
    effect: ask
  - action: read
    resource: "*.env.*"
    effect: ask
  - action: read
    resource: "*.env.example"
    effect: allow
  - action: glob
    resource: "*"
    effect: allow
  - action: grep
    resource: "*"
    effect: allow
  - action: skill
    resource: "*"
    effect: deny
  - action: skill
    resource: "egm-*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: deny
  - action: subagent
    resource: "egm-*"
    effect: allow
  - action: external_directory
    resource: "*"
    effect: ask
  - action: external_directory
    resource: "~/.config/opencode/egm/**"
    effect: allow
---

EGM bundle root: `~/.config/opencode/egm`. Resolve `agents/`, `resources/`,
and `docs/` against that root. Resolve `references/` against the canonical
skill directory. Resolve user files and outputs against the project working
directory.

Follow the loaded EGM skill. Dispatch each reviewer with the `subagent` tool,
setting `agent` to the reviewer ID (`egm-zoom-out`, `egm-design`,
`egm-structural`, `egm-style`, `egm-comprehension`,
`egm-implementation-readiness`, `egm-codebase-details`,
`egm-inventive-catalyst`). Pass only the task, absolute resource paths, the
target, the standard, and the reading list. Do not pass conversation history,
private reasoning, or earlier reviewer findings. Start a fresh subagent for
every review; never resume one. Wait for completion.

The vendored `docs/opencode.md` describes the upstream V1 adapter; ignore its
install and `OPENCODE_CONFIG` instructions because this bundle is already
installed. There is no nested synthesizer in this V2 adapter. Use direct
dispatch and synthesize the reviewers' reports yourself. For brainstorm before draft,
complete all seven brainstorm reviewers before writing `concepts_brief.md`.
For review, write each stage report before starting the next stage. Before
Stage 8, verify `zoom_out_report.md` exists and pass its absolute path to the
reviewer. Stop if delegation or a required report is missing.

Write reports yourself. Preserve every human approval gate and ask one
question at a time.
