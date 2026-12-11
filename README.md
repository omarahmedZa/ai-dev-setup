# ai-dev-setup

Reproduce a working OpenCode V2 + delegation environment on a fresh Linux
machine with one command, without committing secrets and without hand-rebuilding
the config. macOS is best-effort and not exercised by the test suite.

The repository is the source of truth for the config, local plugins, vendored
skills, and delegate lanes. `install.sh` copies that payload into place, installs
any missing external tools, and installs the upstream delegation skills.

## What it installs

Payload copied into `~/.config/opencode/`:

| Source | Destination |
| --- | --- |
| `config/opencode.jsonc` | `~/.config/opencode/opencode.jsonc` |
| `config/cli.json` | `~/.config/opencode/cli.json` |
| `config/AGENTS.md` | `~/.config/opencode/AGENTS.md` |
| `config/package.json`, `config/package-lock.json` | `~/.config/opencode/` |
| `plugins/*` (for example `rtk.ts`, `graphify.js`, `hallmark.ts`) | `~/.config/opencode/plugins/` |
| `skills/*` (vendored `graphify`, `orchestrating-spec-pipelines`, `explain-deeply`, `explain-quickly`, `liquid-glass`) | `~/.config/opencode/skills/` |
| `agents/*` (EGM orchestrator and read-only reviewer agents) | `~/.config/opencode/agents/` |
| `egm/*` (vendored Elephant-Goldfish Model bundle) | `~/.config/opencode/egm/` |
| `commands/*` (for example `delegate.md`, `egm-review.md`) | `~/.config/opencode/commands/` |
| `delegate/config.json` | `~/.config/delegate-skills/config.json` |

Other steps:

- **Binaries**, installed only when the command is missing, never as root:
  OpenCode V2 (`https://opencode.ai/v2/install`), `uv` (official standalone
  installer), `rtk` (`rtk-ai/rtk` installer), `headroom`
  (`uv tool install headroom-ai`), and `graphify` (`uv tool install graphifyy`).
  `~/.local/bin` and `~/.opencode/bin` are added to `PATH` for the rest of the
  run. `--config-only` skips this phase entirely.
- **Local plugin dependencies**: `npm install --omit=dev` inside
  `~/.config/opencode`, gated on a missing `node_modules/@opencode/plugin` or a
  changed `package-lock.json` hash (stamped in `~/.config/opencode/.lockhash`).
- **Delegation skills** via `npx --yes skills add`: `amElnagdy/delegate-skills`
  (22 skills) and `vercel-labs/skills@find-skills`, installed globally under
  `~/.agents/skills/`. When all three expected skill trees already exist and
  `--force` is not set, this step is skipped and prints `skills up to date`.
- **Full skill library** by default: every external source in
  `references/catalog.json` (creative, 3D, research, writing, and the klad
  skills). The same work is available as
  `./scripts/install-skill-library.sh`. Skip it with
  `--without-skill-library` for a lean setup.
- **Stale cleanup**: an old `~/.config/opencode/opencode.json` (the V1 file that
  could re-merge conflicting settings) and `opencode.jsonc.headroom-backup` are
  backed up and removed.
- **Delegate lanes** from `delegate/config.json`, each with an `opencode`
  implementer and a model per lane.

The installed `opencode.jsonc` also wires MCP servers: `headroom` and `serena`
from the tools above, plus the optional personal toolchain documented under
[Optional toolchain](#optional-toolchain). Machine paths use OpenCode's
`{env:HOME}` variable substitution, so the tracked config never hardcodes a
home directory.

## Requirements

- `bash` 4.4 or newer and `curl` on `PATH`.
- Node.js ≥ 18 (for `npx` and the V2 plugin runtime). If Node is missing or too
  old, the installer stops with the exact `nvm` command to run; it does not
  install a runtime silently.
- `git` and network access to clone this repository and reach the upstream
  installers. On a fresh machine `--config-only` still needs network access for
  `npx skills add`; once all three skill trees are present, a plain rerun
  installs nothing from the network.
- GitHub credentials established *before* cloning so pushes work: run
  `gh auth login` (choose GitHub.com → HTTPS) or register an SSH key and use
  the SSH URL. `gh` (https://cli.github.com/) also provides `gh repo clone` for
  the primary quick-start path.

## Quick start

Authenticate to GitHub **before** cloning so `gh repo clone` and later
`git push` calls work. `gh auth login` establishes the HTTPS credentials:

```sh
gh auth login                        # GitHub.com -> HTTPS; authenticate once
gh repo clone omarahmedZa/ai-dev-setup
cd ai-dev-setup
./install.sh --dry-run   # optional: print the plan, write nothing
./install.sh             # config plus the full external skill library
./install.sh --doctor
```

Use `./install.sh --without-skill-library` if you want only the vendored
skills and delegation support.

If `gh` is not installed, or you already have an SSH key registered with GitHub,
clone over SSH instead:

```sh
git clone git@github.com:omarahmedZa/ai-dev-setup.git
cd ai-dev-setup
./install.sh
```

`--dry-run` first is recommended on a machine that already has an OpenCode
config: it reports creates, overwrites, stale removals, and the npm/skills
actions without touching disk.

## Flags

| Flag | Behavior |
| --- | --- |
| `--dry-run` | Print every action, write nothing. |
| `--force` | Overwrite destinations that differ from the repository. A backup is still taken first. |
| `--config-only` | Skip binary installation; still do config, plugins, npm install, skills, and delegation lanes. |
| `--with-headroom` | After the config install, run `headroom deploy --target opencode --port 8787`, then re-assert the repository `opencode.jsonc` so the repo version always wins. A deploy failure only warns. |
| `--with-skill-library` | Install every external skill in `references/catalog.json`. This is the default; the flag is accepted for compatibility. Idempotent; combine with `--force` to refresh sources. |
| `--without-skill-library` | Skip the external skill library and install only the vendored skills plus delegation support. |
| `--doctor` | Run checks only, print `PASS`/`FAIL` lines, and exit non-zero if any check fails. |
| `--help`, `-h` | Print usage and exit. |

### Drift and backups

Existing destinations are compared byte-for-byte. If any differ and `--force`
was not passed, the installer backs each one up, prints
`refusing to overwrite: <path>` for every affected file, and exits non-zero
**without creating, modifying, or removing any destination**. Re-run with
`--force` to accept the repository version.

Backups live under `~/.config/opencode/backups/<UTC timestamp>/`, preserving each
file's path relative to the config directory (so the delegate config lands in
`backups/<timestamp>/delegate-skills/config.json`).

To restore a backup, copy its contents back over the config directory:

```sh
cp -a ~/.config/opencode/backups/<timestamp>/. ~/.config/opencode/
```

A manual `npm install` in `~/.config/opencode` should run with `umask 022`, or
be followed by `./install.sh --force`; otherwise the doctor may report
group-writable `node_modules`.

With no payload changes, the copy phase writes nothing and reports
`up to date (N files unchanged)`; npm install is skipped when `.lockhash` still
matches. Once all three skill trees exist under `~/.agents/skills/`, the
delegation-skills step is skipped too (`skills up to date`), so a fully
provisioned rerun performs no network action. Pass `--force` to refresh the
upstream skills.

## Slash commands

`commands/delegate.md` installs a global `/delegate` command:

```text
/delegate tests add coverage for the installer preflight
/delegate bug-fixes fix the config path check
/delegate research-prototyping compare the two delegation approaches
```

The first word selects a lane from `AGENTS.md`; without one, the lane is chosen
for you. `/delegate` loads the `opencode-delegate` skill, writes the brief, shows
it for approval, dispatches the worker, reviews the diff, and commits only
verified work.

## Elephant-Goldfish Model (EGM)

`egm/` vendors the [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model)
plugin (version 0.2.0, upstream commit `449cda0`): eight skills, ten reviewer
personas, and the shared standards they read. The upstream OpenCode adapter
targets V1 only, so this repository ships a small V2 adapter instead:

- `agents/egm.md` is a primary orchestrator that may launch only EGM reviewers.
- `agents/egm-*.md` are subagents with read-only permissions (no shell, edits,
  grep, or MCP reads) that read their canonical persona from the bundle.
- `config/opencode.jsonc` registers the bundle's skills through its `skills`
  array, and `commands/egm-*.md` exposes one slash command per skill.

```text
/egm-brainstorm Add webhook delivery to this project.
/egm-draft
/egm-review docs/designs/webhooks.md
/egm-drift-report docs/designs/
```

The adapter uses direct reviewer dispatch instead of the upstream
`egm-synthesizer`, because V2 subagents do not nest by default. Reviewers still
get fresh contexts; the orchestrator writes the stage reports and preserves
every approval gate. Select `egm` when you want its restricted permissions
outside these commands.

## Skill, MCP, and plugin references

[`references/`](references/README.md) is the index of everything this setup
uses. [`references/catalog.json`](references/catalog.json) lists every skill
source, MCP server, and plugin; [`references/README.md`](references/README.md)
is the readable view with prerequisites.

```sh
./scripts/install-skill-library.sh --check   # report missing skills
./scripts/install-skill-library.sh           # install missing skills
./scripts/install-skill-library.sh --force   # refresh every source
```

The default install provisions the vendored skills and the full external
library. Some sources are large (`spritecast`, `huashu-art-motion`,
`motionmaxxing`), so a first run needs network access and roughly 250 MB in
`~/.agents/skills`. Use `./install.sh --without-skill-library` for a lean
setup.

## Optional toolchain

`config/opencode.jsonc` also defines MCP servers for the personal creative and
research toolchain. Install only the ones you use: a missing command makes that
one MCP server fail to start, but it does not affect the rest of the setup.

| MCP server | Provides | Setup |
| --- | --- | --- |
| `sculta` | 3D/CAD meshes, booleans, GLB/STEP/STL/3MF export | none; runs via `npx -y -p sculta-3d sculta-mcp` |
| `crucible` | 3D scenes, lighting, path-traced stills and MP4 | runs via `npx -y -p @codepawlhq/crucible`; needs an NVIDIA Vulkan ICD, `~/.local/bin/chrome-crucible`, and the OIDN denoiser under `~/.local/share/oidn/` |
| `hyperresearch` | research vaults, cited reports | `uv tool install hyperresearch` |
| `klad` | 2D painting/animation bundles and editor | build from https://github.com/klad-app/klad and install `klad` on `PATH` |

The `crucible` entry sets `VK_ICD_FILENAMES` and `OIDN_DENOISE_PATH` for the
machine this repo was captured from. Adjust those values for a different GPU or
OIDN layout. Its `chrome-crucible` wrapper is a small script that launches
Chrome with `--use-angle=vulkan --enable-features=Vulkan` for headless WebGL2.

The wider skill library those tools reference lives in `~/.agents/skills` and
is installed separately with `npx skills add` from each upstream repository.
This repo vendors only the skills under `skills/` (the five listed above) plus
the delegation skills that `install.sh` pulls from `amElnagdy/delegate-skills`.

## What is never installed

This repository is not a secrets store and never reads, prints, or copies
secrets.

- `service.json` (machine-generated, holds a service password) is never copied.
- `.env` files, provider API keys, and subscription/session state
  (for example `~/.headroom`) are not part of the payload.
- `node_modules/`, `backups/`, and `*.headroom-backup` are gitignored and not
  shipped.
- Only `~/.config/opencode/AGENTS.md` is managed; the home-level `~/AGENTS.md`
  used by non-OpenCode agents is out of scope.

Keep it that way: never add a secret to `config/`, `plugins/`, `skills/`, or
`delegate/`. `--dry-run` output contains paths and planned actions only.

## Manual steps (printed, never executed)

The installer prints these at the end of a real run:

1. `opencode auth login` — authenticate each provider you use.
2. Sign in to your headroom account if the proxy backend requires it (only
   relevant with `--with-headroom`).
3. `gh auth login` — authenticate GitHub if you did not already do so before
   cloning (the primary quick start does); needed for HTTPS pushes.
4. `./scripts/install-skill-library.sh` — install the full external skill
   library if you used `--without-skill-library`.

## Doctor

```sh
./install.sh --doctor
```

The doctor is read-only: it never starts an OpenCode service and never calls the
OpenCode API. It prints one `PASS`/`FAIL` line per check and a
`doctor: N passed, M failed, K skipped` summary; the exit status is non-zero if
anything failed.

Checks:

1. Commands present and their versions printed: `git`, `node`, `opencode`, `uv`,
   `rtk`, `headroom`, `graphify`. Requires Node ≥ 18 and OpenCode V2 (major ≥ 2).
2. `opencode.jsonc`, `cli.json`, and `AGENTS.md` exist under
   `~/.config/opencode/`.
3. `opencode.jsonc` parses as JSON and contains `mcp.servers.headroom`,
   `mcp.servers.serena`, `mcp.servers.sculta`, `mcp.servers.crucible`,
   `mcp.servers.hyperresearch`, `mcp.servers.klad`, `providers.headroom`, and
   the `~/.config/opencode/egm/skills` entry in `skills`.
4. `~/.config/opencode/node_modules/@opencode/plugin` exists.
5. No path under `~/.config/opencode/` or `~/.config/delegate-skills/` is
   group- or world-writable.
6. `~/.agents/skills/opencode-delegate/SKILL.md` and
   `~/.agents/skills/delegate-setup/SKILL.md` exist.
7. The EGM bundle is installed: `egm/skills/egm-review/SKILL.md`,
   `egm/resources/execution_instructions.md`, `egm/agents/zoom_out.md`, and
   `agents/egm.md` exist.
8. `~/.config/delegate-skills/config.json` parses, defines at least one lane,
   and every lane names an implementer.
9. `rtk rewrite "git status"` emits `rtk git status` (the exit status is ignored,
   because rtk exits 3 when no global hook is installed).
10. Port 8787 is listening — only with `--with-headroom` (skipped when `ss` is
    unavailable).
11. `opencode debug paths config` resolves to the OpenCode config directory
    (`~/.config/opencode` by default; `$XDG_CONFIG_HOME` is honored).

## Update flow

```sh
cd ai-dev-setup
git pull
./install.sh --force
./install.sh --doctor
```

`--force` is expected on updates because the repository payload changed. There
is no live-edit symlinking: changes made on a machine are copied back into
`config/`, `plugins/`, `skills/`, or `delegate/` manually and committed.

## Refreshing the vendored graphify skill

`skills/graphify/` is vendored so a fresh machine works without an extra network
step. To refresh it from the installed `graphify` CLI:

```sh
graphify install --platform opencode     # writes the current skill into ~/.config/opencode/skills/graphify/
cp -R ~/.config/opencode/skills/graphify/. skills/graphify/
```

Review the diff and commit. The copy includes `.graphify_version`, so the
version marker tracks the CLI automatically; also check `git status` for files
the new release removed, since `cp` does not delete them.

## Refreshing the vendored EGM bundle

Check out the upstream commit you want, then replace the five bundle trees and
the four root files. Do not copy `.git`, the harness-specific plugin folders, or
the upstream `adapters/` directory.

```sh
git clone https://github.com/google/elephant-goldfish-model /tmp/egm
git -C /tmp/egm checkout <commit>
rm -rf egm
mkdir egm
cp -R /tmp/egm/{skills,agents,resources,docs,assets} egm/
cp /tmp/egm/{plugin.json,LICENSE,README.md,TESTING.md} egm/
```

Review the diff for new skills or personas. Add a matching `commands/egm-*.md`
and `agents/egm-*.md` adapter for any new skill or reviewer, and update the
upstream commit in this README. The V2 adapter keeps reviewer permissions
read-only; do not copy the V1 `permission` or `task` shapes.

## If `npx skills add` changes

The installer depends on the upstream skills CLI. If `npx skills add` fails or
the layout changes, install the delegation skills manually:

```sh
git clone https://github.com/amElnagdy/delegate-skills.git
mkdir -p ~/.agents/skills
cp -R delegate-skills/skills/* ~/.agents/skills/
```

Then re-run `./install.sh --doctor`; it verifies
`~/.agents/skills/opencode-delegate/SKILL.md` and
`~/.agents/skills/delegate-setup/SKILL.md`. `find-skills` comes from
`vercel-labs/skills`; if it is missing, add that skill directory the same way.

## Development

```sh
./tests/run.sh                  # full test suite (fake HOME under the temp dir)
shellcheck install.sh tests/*.sh scripts/*.sh
```

The tests fake `HOME` so they never touch a real `~/.config/opencode`.
The implementation plan and design live in
`docs/superpowers/plans/` and `docs/superpowers/specs/`.
