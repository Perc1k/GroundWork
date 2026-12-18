#!/usr/bin/env bash
# context-check: is this project's agent context still true, and within budget?
# Reports only; changes nothing. Exit 1 if anything is broken (a missing path or script,
# or always-loaded context over 200 lines), 0 otherwise. Warnings don't fail.
#
#   context-check.sh [project dir]
#
# Budgets (docs/design/context-layer.md): always-loaded under 100 lines (200 hard limit),
# each path-scoped rule under 150 lines, skill descriptions under 300 characters.

ROOT="${1:-.}"
cd "$ROOT" 2>/dev/null || { echo "context-check: can't open $ROOT"; exit 2; }
fails=0 warns=0
ok()   { printf '  \342\234\223 %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*"; warns=$((warns + 1)); }
bad()  { printf '  \342\234\227 %s\n' "$*"; fails=$((fails + 1)); }

has_paths() { sed -n '1,/^---$/{/^paths:/p;}' "$1" 2>/dev/null | grep -q . && head -1 "$1" | grep -qx -- '---'; }

# Always-loaded files: root CLAUDE.md (or .claude/CLAUDE.md), AGENTS.md when imported or alone,
# CLAUDE.local.md, and rules without paths:.
always=""
for f in CLAUDE.md .claude/CLAUDE.md CLAUDE.local.md; do [ -f "$f" ] && always="$always $f"; done
if [ -f AGENTS.md ]; then
  if [ -z "$always" ] || grep -qs '^@AGENTS.md' CLAUDE.md .claude/CLAUDE.md; then always="$always AGENTS.md"; fi
fi
scoped=""
for f in .claude/rules/*.md; do
  [ -f "$f" ] || continue
  if has_paths "$f"; then scoped="$scoped $f"; else always="$always $f"; fi
done

echo "Context check: $(pwd)"
if [ -z "$always" ]; then
  warn "No CLAUDE.md or AGENTS.md. The agent starts every session knowing nothing about this project."
  exit 0
fi

# 1. Budget
lines=0 chars=0
for f in $always; do
  lines=$((lines + $(wc -l < "$f"))); chars=$((chars + $(wc -c < "$f")))
done
tokens=$((chars / 4))
if [ "$lines" -gt 200 ]; then bad "Always-loaded context is $lines lines (~$tokens tokens): over the 200-line limit. Move area-specific parts to .claude/rules/ with paths:, and cut what the code already shows."
elif [ "$lines" -gt 100 ]; then warn "Always-loaded context is $lines lines (~$tokens tokens): over the 100-line budget."
else ok "Always-loaded context: $lines lines (~$tokens tokens) across:$always"; fi
for f in $scoped; do
  n=$(wc -l < "$f")
  [ "$n" -gt 150 ] && warn "$f is $n lines; split it (budget 150)."
done

# Managed GroundWork blocks must be balanced.
for f in $always; do
  s=$(grep -c '<!-- groundwork:[a-z-]*:start -->' "$f"); e=$(grep -c '<!-- groundwork:[a-z-]*:end -->' "$f")
  [ "$s" = "$e" ] || bad "$f has $s GroundWork start markers and $e end markers."
done

# 2. Paths and commands named in backticks
scripts=""
[ -f package.json ] && scripts="$(sed -n '/"scripts"[[:space:]]*:/,/}/p' package.json)"
check_cmd() { # one backticked command
  set -- $1
  case "$1" in
    npm|pnpm|yarn|bun)
      local s="$2"
      case "$2" in run|run-script) s="$3" ;; test|start) s="$2" ;; install|i|add|ci|exec|x|dlx|create|init) return ;; esac
      [ -n "$s" ] || return
      if [ -z "$scripts" ]; then bad "\`$*\`: no package.json scripts here"
      elif printf '%s' "$scripts" | grep -q "\"$s\"[[:space:]]*:"; then :
      else bad "\`$*\`: no \"$s\" script in package.json"; fi ;;
    make)
      [ -n "$2" ] || return
      grep -qsE "^$2:" Makefile makefile GNUmakefile || bad "\`$*\`: no \"$2\" target in the Makefile" ;;
    ./*)
      [ -x "$1" ] || bad "\`$*\`: $1 doesn't exist or isn't executable" ;;
    npx|bunx|uvx) : ;;
    cargo|go|swift|python|python3|uv|pytest|ruff|biome|tsc|just|deno|docker)
      command -v "$1" >/dev/null 2>&1 || warn "\`$*\`: $1 isn't installed on this machine" ;;
  esac
}
looks_like_path() {
  case "$1" in
    http*|*' '*|*'<'*|*'>'*|*'*'*|*'$'*|*'{'*|*'('*|-*|@*|~*|/*|*'#'*|*'='*|*':'*) return 1 ;;
    */*|*.md|*.json|*.ts|*.tsx|*.js|*.mjs|*.py|*.sh|*.yml|*.yaml|*.toml|*.css) return 0 ;;
  esac
  return 1
}
checked=0
for f in $always $scoped; do
  tokens_in="$(grep -o '`[^`]*`' "$f" | tr -d '`' | sort -u)"
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    case "$t" in
      npm\ *|pnpm\ *|yarn\ *|bun\ *|make\ *|./*|npx\ *|cargo\ *|go\ *|swift\ *|python*|uv\ *|pytest*|ruff\ *|biome\ *|tsc*|just\ *|deno\ *|docker\ *)
        checked=$((checked + 1)); check_cmd "$t" ;;
      *)
        if looks_like_path "$t"; then
          checked=$((checked + 1)); p="${t#./}"; p="${p%/}"
          [ -e "$p" ] || bad "$f mentions \`$t\`, which doesn't exist"
        fi ;;
    esac
  done <<EOF
$tokens_in
EOF
done
[ "$fails" -eq 0 ] && ok "$checked paths and commands checked"

# 3. Skills: every model-invoked skill costs its description on every message
n=0
for f in .claude/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  grep -q '^disable-model-invocation: *true' "$f" && continue
  n=$((n + 1))
  d="$(sed -n '2,8p' "$f" | sed -n 's/^description: *//p' | head -1)"
  [ "${#d}" -gt 300 ] && warn "$f: description is ${#d} characters (budget 300)."
done
[ "$n" -gt 8 ] && warn "$n project skills load their descriptions every message; GroundWork aims for 8 or fewer."
[ "$n" -gt 0 ] && [ "$n" -le 8 ] && ok "$n project skills always listed"

echo
if [ "$fails" -gt 0 ]; then echo "$fails problem(s), $warns warning(s). Nothing was changed."; exit 1; fi
echo "No problems. $warns warning(s)."
exit 0
