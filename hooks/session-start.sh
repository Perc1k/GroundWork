#!/usr/bin/env bash
# Claude Code SessionStart hook. If the session opens in a brand-new project,
# tells Claude to offer /kickoff first. Silent everywhere else.

dir="${CLAUDE_PROJECT_DIR:-$PWD}"

# Never in the home folder itself, and never once a brief exists.
[ "$dir" = "$HOME" ] && exit 0
[ -f "$dir/PROJECT_BRIEF.md" ] && exit 0

# "New" means few files and little or no git history.
files=$(find "$dir" -path "$dir/.git" -prune -o -path "$dir/node_modules" -prune -o -type f -print 2>/dev/null | head -50 | wc -l | tr -d ' ')
commits=$(git -C "$dir" rev-list --count HEAD 2>/dev/null || echo 0)
[ "$files" -gt 25 ] && exit 0
[ "$commits" -gt 5 ] && exit 0

cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"This looks like a brand-new project (no PROJECT_BRIEF.md yet). Before anything else, greet the user in one line and offer to start with /kickoff: grilling is the default, or they can just describe the project. If their first message already asks for something specific, do that instead and mention /kickoff once."}}
JSON
