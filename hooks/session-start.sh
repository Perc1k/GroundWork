#!/usr/bin/env bash
# Claude Code SessionStart hook. Plain stdout becomes session context.
#  - Lean mode (LEAN_MODE="on" in config.sh): re-injects the token-efficiency
#    rules on startup, resume, /clear and compaction, which wipe injected context.
#  - New projects: on startup only, tells Claude to offer /kickoff.

here="$(cd "$(dirname "$0")" && pwd)"
LEAN_MODE="off"
# shellcheck source=../config.sh
[ -f "$here/../config.sh" ] && source "$here/../config.sh"

input="$(cat 2>/dev/null || true)"
source_event="$(printf '%s' "$input" | grep -oE '"source" *: *"[a-z]+"' | grep -oE '[a-z]+"$' | tr -d '"')"

if [ "$LEAN_MODE" = "on" ] && [ -f "$here/lean-instruction.md" ]; then
  grep -v '^<!--' "$here/lean-instruction.md"
  echo
fi

# Kickoff nudge: only when a session first starts.
[ -n "$source_event" ] && [ "$source_event" != "startup" ] && exit 0

dir="${CLAUDE_PROJECT_DIR:-$PWD}"
[ "$dir" = "$HOME" ] && exit 0
[ -f "$dir/PROJECT_BRIEF.md" ] && exit 0
[ -f "$dir/CLAUDE.md" ] && exit 0

files=$(find "$dir" -path "$dir/.git" -prune -o -path "$dir/node_modules" -prune -o -type f -print 2>/dev/null | head -50 | wc -l | tr -d ' ')
commits=$(git -C "$dir" rev-list --count HEAD 2>/dev/null || echo 0)
[ "$files" -gt 25 ] && exit 0
[ "$commits" -gt 5 ] && exit 0

echo "GroundWork: this looks like a brand-new project (no PROJECT_BRIEF.md or CLAUDE.md yet). Before anything else, greet the user in one line and offer /kickoff: grilling is the default, or they can just describe the project. If their first message already asks for something specific, do that instead and mention /kickoff once."
