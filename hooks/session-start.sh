#!/usr/bin/env bash
# Claude Code SessionStart hook. Plain stdout becomes session context. It never fails a session.
#  - Lean mode (LEAN_MODE="on" in config): re-injects token-saving rules on startup,
#    resume, /clear and compaction, which wipe injected context.
#  - Brand-new folders: on startup only, tells Claude to offer /kickoff.

# Resolve this script through the ~/.claude/hooks symlink back to the repo (no readlink -f on old macOS).
self="${BASH_SOURCE[0]}"
while [ -L "$self" ]; do
  target="$(readlink "$self")"
  case "$target" in /*) self="$target" ;; *) self="$(dirname "$self")/$target" ;; esac
done
here="$(cd "$(dirname "$self")" && pwd)"

LEAN_MODE="off"
# shellcheck source=../config.sh
[ -f "$here/../config.sh" ] && source "$here/../config.sh"
# shellcheck disable=SC1091
[ -f "$here/../config.local.sh" ] && source "$here/../config.local.sh"

input="$(cat 2>/dev/null || true)"
source_event="$(printf '%s' "$input" | grep -oE '"source" *: *"[a-z]+"' | grep -oE '[a-z]+"$' | tr -d '"')"

if [ "$LEAN_MODE" = "on" ] && [ -f "$here/lean-instruction.md" ]; then
  grep -v '^<!--' "$here/lean-instruction.md"
  echo
  echo "GroundWork precedence: these rules govern how you look things up, not what you deliver. They don't override the craft polish pass, kickoff's proof-command setup, any test the user or a skill asks for, or the rule to ask before installing packages or changing the environment."
  echo
fi

# Kickoff nudge: only when a session first starts, only in folders that look brand new.
[ -n "$source_event" ] && [ "$source_event" != "startup" ] && exit 0

dir="${CLAUDE_PROJECT_DIR:-$PWD}"
case "$dir" in "$HOME"|"$HOME/Desktop"|"$HOME/Downloads"|"$HOME/Documents"|/|/tmp|/private/tmp) exit 0 ;; esac
for f in PROJECT_BRIEF.md CLAUDE.md .claude/CLAUDE.md AGENTS.md skills.lock; do
  [ -e "$dir/$f" ] && exit 0
done

files=$(find "$dir" -path "$dir/.git" -prune -o -path "$dir/node_modules" -prune -o -type f -print 2>/dev/null | head -50 | wc -l | tr -d ' ')
[ "$files" -gt 25 ] && exit 0
commits=$(git -C "$dir" rev-list --count --max-count=6 HEAD 2>/dev/null || echo 0)
[ "$commits" -gt 5 ] && exit 0
# A few files with history is existing code: leave that to /retrofit, offered only on request.
[ "$commits" -gt 0 ] && [ "$files" -gt 3 ] && exit 0

kickoff="/kickoff"
[ -e "$HOME/.claude/skills/kickoff" ] || kickoff="/groundwork:kickoff"
echo "GroundWork: this folder looks like a brand-new project. Before anything else, greet the user in one line and offer $kickoff (a short interview that writes the project brief), or they can just describe the project and start. If their first message already asks for something specific, do that and mention $kickoff once."
exit 0
