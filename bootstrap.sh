#!/usr/bin/env bash
# GroundWork setup. Safe to re-run. README "What setup changes" lists every file it touches.
#
#   ./bootstrap.sh               link GroundWork's skills, add the global CLAUDE.md block, add `newproject`
#   ./bootstrap.sh --core        also install the pinned third-party core skills (skills.lock)
#   ./bootstrap.sh --impeccable  with --core: Impeccable instead of frontend-design
#   ./bootstrap.sh --hook        also add the session-start hook to ~/.claude/settings.json
#   ./bootstrap.sh --fast-explore  opt-in: run Claude Code's codebase searches (the Explore subagent) on Haiku
#   ./bootstrap.sh --all         --core and --hook (not --fast-explore)
#   ./bootstrap.sh --plugin      you installed GroundWork as a Claude Code plugin: skip linking its skills
#   ./bootstrap.sh --diff-lock   show which pinned skills changed upstream (changes nothing)
#   ./bootstrap.sh --uninstall   remove everything GroundWork added

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
HOOK_LINK="$CLAUDE_DIR/hooks/groundwork-session-start.sh"
AGENTS_DIR="$CLAUDE_DIR/agents"
BIN_DIR="$HOME/.local/bin"
SKILLS_CLI="skills@1.11.0"
START="<!-- groundwork:start -->"
END="<!-- groundwork:end -->"

want_core=false want_hook=false want_impeccable=false want_agents=false want_plugin=false mode=install
for arg in "$@"; do
  case "$arg" in
    --core) want_core=true ;;
    --hook) want_hook=true ;;
    --impeccable) want_impeccable=true ;;
    --fast-explore) want_agents=true ;;
    --plugin) want_plugin=true ;;
    --all) want_core=true; want_hook=true ;;
    --diff-lock) mode='diff' ;;
    --uninstall) mode=uninstall ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg (see ./bootstrap.sh --help)" >&2; exit 1 ;;
  esac
done
if $want_impeccable && ! $want_core; then
  echo "--impeccable only works together with --core." >&2; exit 1
fi

say()  { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
skip() { printf '  \033[33m–\033[0m %s\n' "$*"; }
warn() { printf '  \033[31m!\033[0m %s\n' "$*"; }

# True if $1 is a symlink that points into this repo.
links_into_repo() { [ -L "$1" ] && case "$(readlink "$1")" in "$REPO"/*) return 0 ;; esac; return 1; }

# Back up a file: the very first copy is kept forever as .pre-groundwork, the latest as .bak.
backup() {
  [ -f "$1" ] || return 0
  [ -f "$1.pre-groundwork" ] || cp "$1" "$1.pre-groundwork"
  cp "$1" "$1.bak"
}

# Prints the global block: shared rules, plus personal.md if you made one.
global_block() {
  cat "$REPO/CLAUDE.global.md"
  if [ -f "$REPO/personal.md" ]; then printf '\n'; cat "$REPO/personal.md"; fi
}

# Rewrites (or removes, with $2=remove) the marker block in ~/.claude/CLAUDE.md.
# Refuses to touch the file unless it has zero or exactly one well-formed pair of markers.
update_claude_md() {
  local target="$CLAUDE_DIR/CLAUDE.md" action="${1:-write}" starts ends tmp
  mkdir -p "$CLAUDE_DIR"; touch "$target"
  starts=$(tr -d '\r' < "$target" | grep -cxF "$START" || true)
  ends=$(tr -d '\r' < "$target" | grep -cxF "$END" || true)
  tmp="$(mktemp)"
  if [ "$starts" = 1 ] && [ "$ends" = 1 ]; then
    backup "$target"
    global_block > "$tmp.block"
    tr -d '\r' < "$target" | awk -v start="$START" -v end="$END" -v file="$tmp.block" -v act="$action" '
      $0 == start { if (act == "write") { print; while ((getline l < file) > 0) print l; close(file) } skip = 1; next }
      $0 == end   { skip = 0; if (act == "write") print; next }
      !skip' > "$tmp"
    mv "$tmp" "$target"; rm -f "$tmp.block"
    [ "$action" = write ] && ok "updated GroundWork block" || ok "removed GroundWork block"
  elif [ "$starts" = 0 ] && [ "$ends" = 0 ]; then
    rm -f "$tmp"
    if [ "$action" = write ]; then
      backup "$target"
      [ -s "$target" ] && printf '\n' >> "$target"
      { echo "$START"; global_block; echo "$END"; } >> "$target"
      ok "added GroundWork block"
    else
      skip "no GroundWork block found"
    fi
  else
    rm -f "$tmp"
    warn "$target has $starts start and $ends end GroundWork markers. Fix them by hand; nothing changed."
    return 1
  fi
}

# Adds or removes our hook entries in settings.json. $1 = add | remove.
# The workflow learner's entries are added only when LEARN=1 (not in --plugin mode,
# where the plugin's own hooks/hooks.json provides them).
update_settings() {
  command -v node >/dev/null || { warn "Node.js not found, so settings.json wasn't changed. Install Node.js, then re-run."; return 1; }
  local settings="$CLAUDE_DIR/settings.json"
  [ "$1" = add ] && backup "$settings"
  ACTION="$1" SETTINGS="$settings" REPO="$REPO" LEARN="${LEARN:-0}" node -e '
    const fs = require("fs"), path = process.env.SETTINGS, repo = process.env.REPO;
    let s = {};
    if (fs.existsSync(path)) {
      try { s = JSON.parse(fs.readFileSync(path, "utf8") || "{}") || {}; }
      catch (e) { console.error("  ! " + path + " is not valid JSON, so it was left alone: " + e.message); process.exit(1); }
    }
    if (typeof s !== "object" || Array.isArray(s)) { console.error("  ! settings.json is not a JSON object; left alone."); process.exit(1); }
    s.hooks = s.hooks || {};
    const groups = Array.isArray(s.hooks.SessionStart) ? s.hooks.SessionStart : [];
    const ours = h => h && typeof h.command === "string" &&
      (h.command.includes("groundwork-session-start.sh") || h.command.includes(repo + "/hooks/session-start.sh"));
    const kept = groups.map(g => ({ ...g, hooks: (g.hooks || []).filter(h => !ours(h)) })).filter(g => g.hooks.length);
    if (process.env.ACTION === "add") kept.push({ matcher: "startup|resume|clear|compact",
      hooks: [{ type: "command", command: "\"$HOME/.claude/hooks/groundwork-session-start.sh\"" }] });
    if (kept.length) s.hooks.SessionStart = kept; else delete s.hooks.SessionStart;
    const learner = h => h && typeof h.command === "string" && /(checkup|tuneup)\/learn\.sh/.test(h.command);
    const learnCmd = arg => ({ type: "command", command: "\"$HOME/.claude/skills/tuneup/learn.sh\" " + arg });
    const events = { SessionStart: "session-start", UserPromptSubmit: "observe", UserPromptExpansion: "observe",
                     PostToolUse: "observe", PostToolUseFailure: "observe", SessionEnd: "observe" };
    for (const [ev, arg] of Object.entries(events)) {
      const gs = (Array.isArray(s.hooks[ev]) ? s.hooks[ev] : [])
        .map(g => ({ ...g, hooks: (g.hooks || []).filter(h => !learner(h)) })).filter(g => g.hooks.length);
      if (process.env.ACTION === "add" && process.env.LEARN === "1")
        gs.push({ hooks: [{ ...learnCmd(arg), ...(arg === "observe" ? { async: true } : { timeout: 5 }) }] });
      if (gs.length) s.hooks[ev] = gs; else delete s.hooks[ev];
    }
    if (!Object.keys(s.hooks).length) delete s.hooks;
    fs.writeFileSync(path, JSON.stringify(s, null, 2) + "\n");
  '
}

link_skills() {
  mkdir -p "$SKILLS_DIR"
  local skill name dest
  for skill in "$REPO"/skills/*/; do
    name="$(basename "$skill")"; dest="$SKILLS_DIR/$name"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      if ! links_into_repo "$dest"; then skip "$name: something else is already installed there, left alone"; continue; fi
    fi
    ln -sfn "${skill%/}" "$dest"; ok "$name"
  done
  # Prune links to skills that no longer exist in the repo.
  for dest in "$SKILLS_DIR"/*; do
    if links_into_repo "$dest" && [ ! -e "$dest" ]; then rm -f "$dest"; ok "removed stale link $(basename "$dest")"; fi
  done
}

# GroundWork's own subagents (agents/*.md): linked by default, skipped when the plugin provides them.
link_own_agents() {
  mkdir -p "$AGENTS_DIR"
  local agent dest
  for agent in "$REPO"/agents/*.md; do
    [ -f "$agent" ] || continue
    dest="$AGENTS_DIR/$(basename "$agent")"
    if [ -e "$dest" ] && ! links_into_repo "$dest"; then
      skip "$(basename "$agent" .md): you already have your own, left alone"; continue
    fi
    ln -sfn "$agent" "$dest"; ok "$(basename "$agent" .md) subagent"
  done
}
unlink_own_agents() {
  local agent dest
  for agent in "$REPO"/agents/*.md; do
    dest="$AGENTS_DIR/$(basename "$agent")"
    if links_into_repo "$dest"; then rm -f "$dest"; ok "removed linked copy of the $(basename "$agent" .md) subagent (the plugin provides it)"; fi
  done
}

link_agents() {
  mkdir -p "$AGENTS_DIR"
  local agent dest
  for agent in "$REPO"/extras/agents/*.md; do
    dest="$AGENTS_DIR/$(basename "$agent")"
    if [ -e "$dest" ] && ! links_into_repo "$dest"; then
      skip "$(basename "$agent" .md): you already have your own, left alone"; continue
    fi
    ln -sfn "$agent" "$dest"; ok "$(basename "$agent" .md) subagent (model: haiku)"
  done
}

install_core() {
  command -v npx >/dev/null || { warn "npx not found. Install Node.js first."; return 1; }
  local log failed=0 kind repo skill sha
  log="$(mktemp -t groundwork-core.XXXXXX)"
  install_one() {  # repo skill sha
    if npx -y "$SKILLS_CLI" add "$1@$3" -s "$2" -g -a claude-code -y --no-telemetry </dev/null >>"$log" 2>&1; then
      ok "$2  ($1 @ ${3:0:7})"
    else
      failed=$((failed + 1)); warn "$2 failed: $(grep -v '^\s*$' "$log" | tail -1)"
    fi
  }
  remove_global() { npx -y "$SKILLS_CLI" remove "$1" -g -a claude-code -y --no-telemetry </dev/null >>"$log" 2>&1; }

  while read -r kind repo skill sha; do
    case "$kind" in ''|\#*) continue ;; esac
    case "$kind" in
      design)
        if [ "$skill" = impeccable ]; then
          $want_impeccable && install_one "$repo" "$skill" "$sha"
        elif $want_impeccable; then
          [ -e "$SKILLS_DIR/$skill" ] && remove_global "$skill" && ok "removed $skill (Impeccable replaces it)"
        elif [ -e "$SKILLS_DIR/impeccable" ]; then
          skip "$skill skipped: Impeccable is installed (never both)"
        else
          install_one "$repo" "$skill" "$sha"
        fi ;;
      needs-ast-grep)
        if command -v ast-grep >/dev/null; then install_one "$repo" "$skill" "$sha"
        else skip "$skill skipped: install the CLI first (brew install ast-grep), then re-run"; fi ;;
      *) install_one "$kind" "$repo" "$skill" ;;   # plain line: repo skill sha
    esac
  done < "$REPO/skills.lock"

  if grep -qiE 'audit|warn|risk' "$log"; then
    echo; say "  Installer warnings (read these):"
    grep -iE 'audit|warn|risk' "$log" | grep -v 'Review skills before use' | sed 's/^/    /' | sort -u || true
  fi
  echo "  Full install log: $log"
  [ "$failed" -eq 0 ] || { warn "$failed skill(s) failed to install."; return 1; }
}

# Where the skill repos live. Tests point this at local repos.
GIT_BASE="${GROUNDWORK_GIT_BASE:-https://github.com}"

# Prints every folder holding a skill at a commit, one per line: folders named after the
# skill (repos often ship one copy per agent, and the installer may pick any of them),
# otherwise the one whose SKILL.md says "name: <skill>". Test fixtures are skipped.
skill_dirs() { # <git dir> <commit> <skill>
  local paths p hits
  paths="$(git -C "$1" ls-tree -r --name-only "$2" 2>/dev/null | grep -E '(^|/)SKILL\.md$' | grep -vE '(^|/)tests?/')" || return 1
  hits="$(printf '%s\n' "$paths" | grep -E "(^|/)$3/SKILL\.md$")"
  if [ -z "$hits" ]; then
    for p in $paths; do
      grep -qx "name: *$3" <<<"$(git -C "$1" show "$2:$p" 2>/dev/null | sed -n '2,6p')" && { hits="$p"; break; }
    done
  fi
  [ -n "$hits" ] && printf '%s\n' "$hits" | sed 's#/SKILL\.md$##; s#^SKILL\.md$#.#'
}

diff_lock() {
  say "Upstream changes to each pinned skill (review the link before bumping skills.lock)"
  local tmp kind repo skill sha head dir now n g
  tmp="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" EXIT
  while read -r kind repo skill sha; do
    case "$kind" in ''|\#*) continue ;; design|needs-ast-grep) ;; *) sha="$skill"; skill="$repo"; repo="$kind" ;; esac
    g="$tmp/$(printf '%s' "$repo" | tr '/' '_')"
    if [ ! -d "$g" ]; then
      git clone -q --bare --filter=blob:none "$GIT_BASE/$repo" "$g" >/dev/null 2>&1 \
        || git clone -q --bare "$GIT_BASE/$repo" "$g" >/dev/null 2>&1 \
        || { mkdir -p "$g.failed" "$g"; }
    fi
    if [ -d "$g.failed" ]; then warn "$repo $skill: couldn't reach $GIT_BASE/$repo"; continue; fi
    head="$(git -C "$g" rev-parse HEAD 2>/dev/null)"
    if [ "$head" = "$sha" ]; then ok "$repo $skill: up to date"; continue; fi
    dir="$(skill_dirs "$g" "$sha" "$skill")" || dir=""
    if [ -z "$dir" ]; then warn "$repo $skill: not found at the pinned commit (check skills.lock)"; continue; fi
    now="$(skill_dirs "$g" "$head" "$skill")" || now=""
    if [ -z "$now" ]; then
      skip "$repo $skill: removed or moved upstream: $GIT_BASE/$repo/compare/${sha:0:12}...${head:0:12}"
      continue
    fi
    # One path per line; skill folder names never hold spaces or newlines.
    # shellcheck disable=SC2046
    n="$(git -C "$g" diff --name-only "$sha" "$head" -- $(printf '%s\n%s\n' "$dir" "$now" | sort -u) 2>/dev/null | grep -c .)" || n=0
    if [ "$n" -gt 0 ] || [ "$now" != "$dir" ]; then
      skip "$repo $skill: $n file(s) changed in $(printf '%s' "$now" | tr '\n' ' ' | sed 's/ $//; s/ /, /g'): $GIT_BASE/$repo/compare/${sha:0:12}...${head:0:12}"
    else
      ok "$repo $skill: unchanged (other files in the repo moved on)"
    fi
  done < "$REPO/skills.lock"
}

uninstall() {
  say "Removing GroundWork"
  local dest names=""
  for dest in "$SKILLS_DIR"/*; do
    if links_into_repo "$dest"; then rm -f "$dest"; ok "skill link $(basename "$dest")"; fi
  done
  links_into_repo "$BIN_DIR/newproject" && rm -f "$BIN_DIR/newproject" && ok "newproject"
  [ -L "$HOOK_LINK" ] && rm -f "$HOOK_LINK" && ok "hook link"
  for dest in "$AGENTS_DIR"/*.md; do
    if links_into_repo "$dest"; then rm -f "$dest"; ok "subagent $(basename "$dest" .md)"; fi
  done
  update_claude_md remove || true
  [ -f "$CLAUDE_DIR/settings.json" ] && update_settings remove && ok "hook entries (session start, workflow learner)"
  names="$(grep -vE '^\s*(#|$)' "$REPO/skills.lock" | awk '{ print ($1 == "design" || $1 == "needs-ast-grep") ? $3 : $2 }' | tr '\n' ' ')"
  echo
  echo "Third-party skills were left in place. To remove them too:"
  echo "  npx $SKILLS_CLI remove $names-g -a claude-code"
  echo "Your original files are saved as *.pre-groundwork in $CLAUDE_DIR."
}

case "$mode" in
  diff) diff_lock; exit 0 ;;
  uninstall) uninstall; exit 0 ;;
esac

status=0

if $want_plugin; then
  say "1. GroundWork skills come from the plugin"
  for dest in "$SKILLS_DIR"/*; do
    if links_into_repo "$dest"; then rm -f "$dest"; ok "removed linked copy of $(basename "$dest") (the plugin provides it)"; fi
  done
  unlink_own_agents
  ok "use /groundwork:kickoff, /groundwork:retrofit, /groundwork:shop, /groundwork:launch, /groundwork:tuneup"
else
  say "1. GroundWork skills → $SKILLS_DIR"
  link_skills
  link_own_agents
fi

say "2. Global instructions → $CLAUDE_DIR/CLAUDE.md"
update_claude_md write || status=1

say "3. newproject command → $BIN_DIR"
mkdir -p "$BIN_DIR"
chmod +x "$REPO/scripts/newproject" "$REPO/hooks/session-start.sh"
if [ -e "$BIN_DIR/newproject" ] && ! links_into_repo "$BIN_DIR/newproject"; then
  skip "something else is already at $BIN_DIR/newproject, left alone"
else
  ln -sfn "$REPO/scripts/newproject" "$BIN_DIR/newproject"; ok "newproject"
fi
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) skip "$BIN_DIR is not on your PATH. Add to ~/.zshrc:  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

if $want_core; then
  say "4. Core third-party skills, pinned by skills.lock"
  install_core || status=1
fi

# 0.8.0 renamed checkup to tuneup: point any learner hooks from an older install at the new path.
if [ -f "$CLAUDE_DIR/settings.json" ] && grep -q '/skills/checkup/learn.sh' "$CLAUDE_DIR/settings.json"; then
  sed -i.bak 's#/skills/checkup/learn\.sh#/skills/tuneup/learn.sh#g' "$CLAUDE_DIR/settings.json" && rm -f "$CLAUDE_DIR/settings.json.bak"
  ok "learner hooks moved to the renamed tuneup skill"
fi

if $want_hook; then
  say "5. Session-start hook → $CLAUDE_DIR/settings.json"
  mkdir -p "$(dirname "$HOOK_LINK")"
  ln -sfn "$REPO/hooks/session-start.sh" "$HOOK_LINK"
  if $want_plugin; then learn=0; else learn=1; fi
  if LEARN="$learn" update_settings add; then
    ok "hook entry (runs $HOOK_LINK)"
    [ "$learn" = 1 ] && ok "workflow learner hooks (inactive until you turn learning on with /tuneup)"
  else status=1; fi
fi

if $want_agents; then
  say "6. Faster, cheaper codebase search → $AGENTS_DIR"
  link_agents
fi

echo
if [ "$status" -eq 0 ]; then say "Done. Start something:  newproject <name>   (or open a folder in Claude and type /kickoff)"
else say "Finished with problems; see the ! lines above."; fi
exit "$status"
