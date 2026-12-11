# Repository references

This directory is the index of every skill, MCP server, and plugin the setup
uses. `catalog.json` is the machine-readable source consumed by
`scripts/install-skill-library.sh`; this page is the human-readable view.

Vendored entries ship in this repository and are installed by `install.sh`.
External entries live under `~/.agents/skills` and are installed by
`scripts/install-skill-library.sh` or `./install.sh --with-skill-library`.

## Skills

### Vendored

| Skill | Path | Notes |
| --- | --- | --- |
| `graphify` | `skills/graphify` | Knowledge graph and query workflow. |
| `orchestrating-spec-pipelines` | `skills/orchestrating-spec-pipelines` | Multi-phase spec orchestration. |
| `explain-deeply` | `skills/explain-deeply` | Long-form explanation workflow. |
| `explain-quickly` | `skills/explain-quickly` | Short answer workflow. |
| `liquid-glass` | `skills/liquid-glass` | Apple Liquid Glass design and implementation. |
| `egm-*` (8 skills) | `egm/skills/` | Elephant-Goldfish Model bundle. |

### External

| Source | Skills | Used for |
| --- | --- | --- |
| `amElnagdy/delegate-skills` | `*-delegate`, `delegate-setup` (22) | Delegation lanes and `/delegate`. |
| `vercel-labs/skills` | `find-skills` | Skill discovery. |
| `mankidev/antialgorithm` | `antialgorithm` | Creative direction. |
| `Nutlope/hallmark` | `hallmark` | UI design floor and lint hook. |
| `codepawl/crucible` | `build-crucible-scene`, `render-crucible-media` | Crucible MCP workflows. |
| `jordan-gibbs/hyperresearch` | `deep-research` | Cited research reports. |
| `enesozturk/dimensional-drawing` | `dimensional-drawing`, `dimensional-drawing-motion` | Anatomy and motion sheets. |
| `alchaincyf/huashu-art-motion` | `huashu-art-motion` | Art and explainer animation. |
| `Tejashmakwana/motionmaxxing` | `motionmaxxing` | Launch films and motion graphics. |
| `uilianks/pxl` | `pxl-pixel-art` | Pixel art generation. |
| `Sunghwan0112/spritecast` | `spritecast` | Game-ready sprites. |
| `wrong-nebula/sculta` | `sculta` | 3D/CAD modeling for the sculta MCP. |
| `conorbronsdon/avoid-ai-writing` | `avoid-ai-writing` | Remove AI writing tells. |
| `blader/humanizer` | `humanizer` | Rewrite prose without AI tells. |
| `klad-app/klad` | `klad`, `klad-drawing`, `klad-pixel` | 2D drawing and pixel art for the klad MCP. |

Install or check the external library:

```sh
./scripts/install-skill-library.sh --check   # report missing skills
./scripts/install-skill-library.sh           # install what is missing
./scripts/install-skill-library.sh --force   # refresh everything
./install.sh                                 # installs the library by default
./install.sh --without-skill-library         # skip the external library
```

## MCP servers

| Server | Config key | Command | Prerequisites |
| --- | --- | --- | --- |
| `headroom` | `mcp.servers.headroom` | `headroom mcp serve` | `uv tool install headroom-ai`; account if the proxy needs one. |
| `serena` | `mcp.servers.serena` | `uvx --from git+https://github.com/oraios/serena ...` | `uv`; no separate install. |
| `sculta` | `mcp.servers.sculta` | `npx -y -p sculta-3d sculta-mcp` | Node.js and network on first launch. |
| `crucible` | `mcp.servers.crucible` | `npx -y -p @codepawlhq/crucible crucible-mcp ...` | NVIDIA Vulkan ICD, `~/.local/bin/chrome-crucible`, OIDN under `~/.local/share/oidn/`. |
| `hyperresearch` | `mcp.servers.hyperresearch` | `hyperresearch mcp` | `uv tool install hyperresearch`; `hyperresearch init` per project. |
| `klad` | `mcp.servers.klad` | `klad mcp --root ~/Documents` | Build https://github.com/klad-app/klad and put `klad` on `PATH`. |
| `opencode_console` | built in | provided by OpenCode Console | Connected Console workspace. |

The `crucible` entry sets `VK_ICD_FILENAMES` and `OIDN_DENOISE_PATH` for the
machine this repo was captured from. Adjust them for another GPU or OIDN
layout. `chrome-crucible` launches Chrome with
`--use-angle=vulkan --enable-features=Vulkan` for headless WebGL2.

## Plugins

| Plugin | Source | Requires |
| --- | --- | --- |
| `superpowers` | `superpowers@git+https://github.com/obra/superpowers.git` | OpenCode installs the package from the git reference. |
| `rtk` | `plugins/rtk.ts` | `rtk` binary. |
| `graphify` | `plugins/graphify.js` | `graphify` CLI and `graphify-out/graph.json`. |
| `hallmark` | `plugins/hallmark.ts` | `hallmark` skill from `Nutlope/hallmark`. |
| `EGM` | `agents/egm.md`, `agents/egm-*.md`, `egm/` | Setup payload only. |

The `plugins` array in `config/opencode.jsonc` contains the package plugin;
the three local `.ts`/`.js` files are copied into `~/.config/opencode/plugins/`.
