#!/usr/bin/env bash
# GroundWork test suite. Runs offline in throwaway HOME folders; never touches your real ~/.claude.
#   ./tests/run.sh
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pass=0 fail=0
check() {  # description, then a command that must succeed
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then pass=$((pass + 1)); printf '  ok    %s\n' "$desc"
  else fail=$((fail + 1)); printf '  FAIL  %s\n' "$desc"; fi
}
fresh_home() { local h; h="$(mktemp -d)"; mkdir -p "$h/.claude"; echo "$h"; }
bootstrap() { HOME="$1" PATH="$1/.local/bin:$PATH" "$REPO/bootstrap.sh" "${@:2}"; }
count() { grep -cxF "$1" "$2" || true; }

echo "Skills"
for f in "$REPO"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$f")")"
  check "$name has frontmatter name matching its folder" grep -qx "name: $name" "$f"
  check "$name has a description" grep -q '^description: .\{40,\}' "$f"
  check "$name is under 500 lines" test "$(wc -l < "$f")" -lt 500
done
for link in "$REPO"/skills/*/*; do
  [ -L "$link" ] && check "link $(basename "$(dirname "$link")")/$(basename "$link") resolves" test -e "$link"
done

echo "Lockfile"
check "skills.lock entries all have 40-char commit SHAs" bash -c "grep -vE '^\s*(#|$)' '$REPO/skills.lock' | awk '{print \$NF}' | grep -vqE '^[0-9a-f]{40}$' && exit 1 || exit 0"

echo "Install"
H="$(fresh_home)"
printf '# My notes\nnever push to main\n' > "$H/.claude/CLAUDE.md"
echo '{"model":"opus","hooks":{"PreToolUse":[]}}' > "$H/.claude/settings.json"
check "bootstrap --hook succeeds" bootstrap "$H" --hook
check "skills linked" test -L "$H/.claude/skills/kickoff"
check "user notes kept" grep -q 'never push to main' "$H/.claude/CLAUDE.md"
check "exactly one block" test "$(count '<!-- groundwork:start -->' "$H/.claude/CLAUDE.md")" = 1
check "original backed up once" test -f "$H/.claude/CLAUDE.md.pre-groundwork"
check "settings.json keeps other keys" grep -q '"model": "opus"' "$H/.claude/settings.json"
check "hook command is quoted and stable" grep -q 'groundwork-session-start.sh' "$H/.claude/settings.json"
check "hook link resolves" test -e "$H/.claude/hooks/groundwork-session-start.sh"
check "newproject linked" test -L "$H/.local/bin/newproject"
check "re-run succeeds" bootstrap "$H" --hook
check "re-run keeps one block" test "$(count '<!-- groundwork:start -->' "$H/.claude/CLAUDE.md")" = 1
check "re-run keeps one hook entry" test "$(grep -c 'groundwork-session-start.sh' "$H/.claude/settings.json")" = 1
check "pre-groundwork backup still the original" bash -c "! grep -q groundwork '$H/.claude/CLAUDE.md.pre-groundwork'"
check "--impeccable without --core is refused" bash -c "! HOME='$H' '$REPO/bootstrap.sh' --impeccable"
check "unknown flag is refused" bash -c "! HOME='$H' '$REPO/bootstrap.sh' --nope"

echo "CLAUDE.md marker safety"
H2="$(fresh_home)"
printf '# Mine\n<!-- groundwork:start -->\nold block\nkeep this line\n' > "$H2/.claude/CLAUDE.md"
check "missing end marker: refuses" bash -c "! HOME='$H2' '$REPO/bootstrap.sh'"
check "missing end marker: nothing deleted" grep -q 'keep this line' "$H2/.claude/CLAUDE.md"
H3="$(fresh_home)"
printf '# Mine\r\n<!-- groundwork:start -->\r\nold block\r\n<!-- groundwork:end -->\r\nafter\r\n' > "$H3/.claude/CLAUDE.md"
check "CRLF file: block replaced" bash -c "HOME='$H3' '$REPO/bootstrap.sh' && grep -q '^# GroundWork' '$H3/.claude/CLAUDE.md' && ! grep -q 'old block' '$H3/.claude/CLAUDE.md' && grep -q after '$H3/.claude/CLAUDE.md'"
H4="$(fresh_home)"; echo '{ bad json,' > "$H4/.claude/settings.json"
check "invalid settings.json: left untouched" bash -c "! HOME='$H4' '$REPO/bootstrap.sh' --hook; grep -q 'bad json' '$H4/.claude/settings.json'"

echo "Hook"
hook="$H/.claude/hooks/groundwork-session-start.sh"
E="$(mktemp -d)"
check "empty folder on startup: offers kickoff" bash -c "echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook' | grep -q kickoff"
check "empty folder on resume: silent" bash -c "test -z \"\$(echo '{\"source\":\"resume\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook')\""
check "folder with CLAUDE.md: silent" bash -c "touch '$E/CLAUDE.md'; test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook')\""
check "GroundWork repo itself: silent" bash -c "test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$REPO' '$hook')\""
F="$(mktemp -d)"  # an empty home folder: the only reason to stay silent is that it's $HOME
check "home folder: silent" bash -c "test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$F' CLAUDE_PROJECT_DIR='$F' '$REPO/hooks/session-start.sh')\""
check "no stdin: still exits 0" bash -c "HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook' </dev/null"
check "path with spaces: hook runs" bash -c "S='$(mktemp -d)/My Projects'; mkdir -p \"\$S\"; echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR=\"\$S\" sh -c '\"$hook\"' | grep -q kickoff"

echo "newproject"
check "refuses bad names" bash -c "! HOME='$H' '$REPO/bin/newproject' 'bad name'"
check "--github refused without GITHUB_USER" bash -c "! HOME='$H' PATH='/usr/bin:/bin' '$REPO/bin/newproject' gw-test --github"

echo "Uninstall"
check "uninstall succeeds" bootstrap "$H" --uninstall
check "skill links removed" test ! -e "$H/.claude/skills/kickoff"
check "block removed, notes kept" bash -c "! grep -q groundwork:start '$H/.claude/CLAUDE.md' && grep -q 'never push to main' '$H/.claude/CLAUDE.md'"
check "hook entry removed, other settings kept" bash -c "! grep -q groundwork '$H/.claude/settings.json' && grep -q opus '$H/.claude/settings.json'"
check "newproject removed" test ! -e "$H/.local/bin/newproject"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
