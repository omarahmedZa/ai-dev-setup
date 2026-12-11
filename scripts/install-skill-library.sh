#!/usr/bin/env bash
# Install every external skill listed in references/catalog.json.
#
# The base installer provisions the vendored skills and the delegation
# support skills. This script provisions the wider library that AGENTS.md
# references: creative, 3D, research, and writing skills. It is idempotent:
# sources whose skills are all present are skipped unless --force is passed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
CATALOG="$ROOT/references/catalog.json"
SKILLS_DIR="${HOME}/.agents/skills"

DRY_RUN=false
FORCE=false
CHECK=false

usage() {
  cat <<'EOF'
Usage: scripts/install-skill-library.sh [OPTIONS]

Install the external skills listed in references/catalog.json.

Options:
  --dry-run   Print the commands, write nothing
  --force     Reinstall sources even when every skill is present
  --check     Report missing skills and exit non-zero; install nothing
  --help      Show this help and exit
EOF
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

parse_args() {
  while (( $# > 0 )); do
    case "$1" in
      --dry-run) DRY_RUN=true ;;
      --force) FORCE=true ;;
      --check) CHECK=true ;;
      --help | -h) usage; exit 0 ;;
      *) printf 'error: unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
  done
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing required command: $1${2:+ ($2)}"
}

# Emit one tab-separated line per external source: source, comma-separated
# skills, description. Node is already required by the base installer.
catalog_entries() {
  node -e '
    const fs = require("fs");
    const catalog = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    for (const entry of catalog.skills.external) {
      process.stdout.write(
        [entry.source, entry.skills.join(","), entry.description || ""].join("\t") + "\n",
      );
    }
  ' "$CATALOG"
}

install_source() {
  local source=$1 skills=$2 description=$3
  local -a names=() args=(--yes skills add "$source")
  local name missing=0
  IFS=',' read -r -a names <<< "$skills"

  for name in "${names[@]}"; do
    [[ -f "$SKILLS_DIR/$name/SKILL.md" ]] || missing=$((missing + 1))
  done

  if (( missing == 0 )) && [[ "$FORCE" != true ]]; then
    printf 'up to date %s (%d skills)\n' "$source" "${#names[@]}"
    return 0
  fi

  if [[ "$CHECK" == true ]]; then
    printf 'missing %s: %s\n' "$source" "$skills"
    return 1
  fi

  for name in "${names[@]}"; do
    args+=(--skill "$name")
  done
  args+=(-g -y)

  if [[ "$DRY_RUN" == true ]]; then
    printf 'would run: npx %s\n' "${args[*]}"
    return 0
  fi

  printf 'installing %s (%s)\n' "$source" "$description"
  if ! npx "${args[@]}"; then
    printf 'warning: failed to install %s\n' "$source" >&2
    return 1
  fi
}

main() {
  parse_args "$@"
  [[ -f "$CATALOG" ]] || die "catalog not found: $CATALOG"
  need_cmd node
  if [[ "$DRY_RUN" != true && "$CHECK" != true ]]; then
    need_cmd npx "install Node.js >= 18"
  fi

  local source skills description failed=0 missing=0
  while IFS=$'\t' read -r source skills description; do
    [[ -n "$source" ]] || continue
    if ! install_source "$source" "$skills" "$description"; then
      if [[ "$CHECK" == true ]]; then
        missing=$((missing + 1))
      else
        failed=1
      fi
    fi
  done < <(catalog_entries)

  if [[ "$CHECK" == true ]]; then
    if (( missing > 0 )); then
      printf '%d source(s) have missing skills\n' "$missing"
      return 1
    fi
    printf 'all catalog skills are installed\n'
    return 0
  fi

  (( failed == 0 ))
}

main "$@"
