# shellcheck shell=bash

test_config_is_valid_json() {
  check node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))' \
    "$ROOT/config/opencode.jsonc"
  assert_exit 0
}
test_config_uses_v2_shapes() {
  check node -e '
    const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));
    if(!d.mcp?.servers?.headroom) throw new Error("mcp.servers.headroom");
    if(!d.mcp?.servers?.serena) throw new Error("mcp.servers.serena");
    if(!d.mcp?.servers?.sculta) throw new Error("mcp.servers.sculta");
    if(!d.mcp?.servers?.crucible) throw new Error("mcp.servers.crucible");
    if(!d.mcp?.servers?.hyperresearch) throw new Error("mcp.servers.hyperresearch");
    if(!d.mcp?.servers?.klad) throw new Error("mcp.servers.klad");
    if(!d.providers?.headroom) throw new Error("providers.headroom");
    if(!Array.isArray(d.skills) || !d.skills.includes("~/.config/opencode/egm/skills"))
      throw new Error("skills entry");
    if(d.mcp?.headroom) throw new Error("v1 mcp");
    if(d.provider) throw new Error("v1 provider");
  ' "$ROOT/config/opencode.jsonc"; assert_exit 0
}
test_payload_has_no_absolute_home_paths() {
  local dir
  for dir in config plugins skills commands agents egm references scripts delegate; do
    check test -d "$ROOT/$dir"; assert_exit 0
  done
  # The vendored EGM docs quote upstream examples that contain /Users/ paths;
  # configuration and skill text must stay portable.
  check bash -c '! grep -RE --exclude-dir=docs "/(home|Users|root)/" "$@"' _ \
    "$ROOT/config" "$ROOT/plugins" "$ROOT/skills" "$ROOT/commands" \
    "$ROOT/agents" "$ROOT/egm" "$ROOT/delegate"
  assert_exit 0
}

test_delegate_command_is_available() {
  local cmd="$ROOT/commands/delegate.md"
  check test -f "$cmd"; assert_exit 0
  check grep -q '^description:' "$cmd"; assert_exit 0
  check grep -qF -- '$ARGUMENTS' "$cmd"; assert_exit 0
  check grep -qF -- 'opencode-delegate' "$cmd"; assert_exit 0
  check grep -qF -- '--lane' "$cmd"; assert_exit 0
}
test_plugins_import_v2_package_only() {
  check grep -q '@opencode/plugin' "$ROOT/plugins/rtk.ts"; assert_exit 0
  check grep -q '@opencode/plugin' "$ROOT/plugins/graphify.js"; assert_exit 0
  check grep -q '@opencode/plugin' "$ROOT/plugins/hallmark.ts"; assert_exit 0
  check grep -q '@opencode-ai/plugin' "$ROOT/config/package.json"; assert_exit 1
}
# npm derives a lockfile root name from the directory when package.json has no
# identity, which rewrites the committed lock in ~/.config/opencode.
test_package_json_has_stable_identity() {
  check node -e '
    const p=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));
    if(p.name!=="opencode") throw new Error("name="+p.name);
    if(p.version!=="0.0.0") throw new Error("version="+p.version);
    if(p.private!==true) throw new Error("private="+p.private);
  ' "$ROOT/config/package.json"; assert_exit 0
}
test_delegate_lanes_are_valid() {
  check node -e '
    const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));
    const lanes=Object.entries(d.lanes||{});
    if(lanes.length!==7) throw new Error("expected 7 lanes");
    for(const [id,l] of lanes) if(!l.implementer) throw new Error(id+" missing implementer");
  ' "$ROOT/delegate/config.json"; assert_exit 0
}
test_vendored_skills_have_frontmatter() {
  for s in graphify orchestrating-spec-pipelines explain-deeply explain-quickly liquid-glass; do
    check grep -q '^name:' "$ROOT/skills/$s/SKILL.md"; assert_exit 0
  done
}

test_catalog_covers_external_skills() {
  check node -e '
    const fs=require("fs");
    const c=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
    const ext=c.skills?.external;
    if(!Array.isArray(ext)||ext.length===0) throw new Error("skills.external");
    for(const e of ext){
      if(!e.source||!Array.isArray(e.skills)||e.skills.length===0)
        throw new Error("bad source "+JSON.stringify(e.source));
    }
    for(const key of ["mcp","plugins"]){
      if(!Array.isArray(c[key])||c[key].length===0) throw new Error(key);
    }
  ' "$ROOT/references/catalog.json"; assert_exit 0
  check test -x "$ROOT/scripts/install-skill-library.sh"; assert_exit 0
}

test_egm_bundle_is_complete() {
  local skill agent
  for skill in egm-bootstrap egm-brainstorm egm-draft egm-drift-report \
               egm-lite egm-resolve egm-review egm-review-loop; do
    check grep -q '^name:' "$ROOT/egm/skills/$skill/SKILL.md"; assert_exit 0
  done
  for agent in bootstrap_orchestrator codebase_details comprehension design_critic \
               implementation_readiness inventive_catalyst structural style synthesizer zoom_out; do
    check test -f "$ROOT/egm/agents/$agent.md"; assert_exit 0
  done
  check test -f "$ROOT/egm/resources/execution_instructions.md"; assert_exit 0
  check test -f "$ROOT/agents/egm.md"; assert_exit 0
  check test -f "$ROOT/agents/egm-zoom-out.md"; assert_exit 0
  check test -f "$ROOT/commands/egm-review.md"; assert_exit 0
}
