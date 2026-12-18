#!/usr/bin/env bash
# GroundWork workflow learner. Local, opt-in, metadata only. See docs/design/workflow-learner.md.
#
#   learn.sh observe         hook entry: reads one hook event on stdin, appends one metadata line
#   learn.sh session-start   hook entry: cleanup, and at most a weekly one-line tuneup reminder
#   learn.sh optin | optout  turn learning on (creates the profile) or off (deletes recorded events)
#   learn.sh decline         remember "not now" for the turn-on question, so it isn't asked again
#   learn.sh status          is it on, and how much data is there
#   learn.sh summary [dir]   last 30 days as markdown; [dir] = project to check installed skills in
#   learn.sh profile [dir]   refresh the numbers section of profile.md (your sections are left alone)
#   learn.sh record <id> <try|never|snooze>   remember a decision on a suggestion
#   learn.sh checked         note that a tuneup just ran (resets the reminder)
#
# Never stores message text, tool inputs or outputs, file paths, command lines or URLs.
# Hook entry points always exit 0 and print nothing unless a reminder is due.

GW="${GROUNDWORK_LEARN_HOME:-$HOME/.claude/groundwork}"
STATE="$GW/state"; EVENTS="$GW/events"; SESS="$GW/sessions"; PROFILE="$GW/profile.md"; LEDGER="$GW/recommendations.md"
KEEP_DAYS=30

now() { date -u +%s; }
today() { date -u +%Y-%m-%d; }
opted_in() { [ -f "$STATE" ] && grep -qx 'opted_in=1' "$STATE"; }
get() { [ -f "$STATE" ] && sed -n "s/^$1=//p" "$STATE" | tail -1; }
put() { # key value
  mkdir -p "$GW"; touch "$STATE"
  grep -v "^$1=" "$STATE" > "$STATE.tmp" 2>/dev/null; printf '%s=%s\n' "$1" "$2" >> "$STATE.tmp"; mv "$STATE.tmp" "$STATE"
}
hash12() { # salted hash of stdin, 12 hex chars
  { printf '%s:' "$(get salt)"; cat; } | if command -v shasum >/dev/null 2>&1; then shasum -a 256; elif command -v sha256sum >/dev/null 2>&1; then sha256sum; else cksum; fi | cut -c1-12
}
clean() { printf '%s' "$1" | tr -cd 'A-Za-z0-9:._-' | cut -c1-80; }  # only safe characters reach the log
jstr() { # first string value for key $1 in $IN
  printf '%s' "$IN" | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" | head -1 \
    | sed -E "s/^\"$1\"[[:space:]]*:[[:space:]]*\"//; s/\"$//"
}
jnum() { printf '%s' "$IN" | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*[0-9]+" | head -1 | grep -oE '[0-9]+$'; }
emit() { # json fields (already safe) -> today's log
  mkdir -p "$EVENTS"; chmod 700 "$GW" 2>/dev/null
  printf '{"t":%s,%s}\n' "$(now)" "$1" >> "$EVENTS/$(today).jsonl"
}

bash_category() { # classify a command without keeping it
  case "$1" in
    *"npm test"*|*"npm run test"*|*"yarn test"*|*"bun test"*|*vitest*|*jest*|*pytest*|*"go test"*|*"swift test"*|*"playwright test"*|*"tests/run.sh"*) echo test ;;
    *"git revert"*|*"git restore"*|*"git reset"*|*"git checkout --"*|*"git stash"*) echo revert ;;
    *"npm run build"*|*"pnpm build"*|*"yarn build"*|*"next build"*|*"vite build"*|*"cargo build"*|*"go build"*|*tsc*|*"make "*|make) echo build ;;
    *"npm install"*|*"npm i "*|*"pnpm add"*|*"yarn add"*|*"pip install"*|*"brew install"*|*"cargo add"*|*"npx skills"*|*"npx -y skills"*) echo install ;;
    *"npm run lint"*|*eslint*|*biome*|*ruff*|*prettier*) echo lint ;;
    git*|*" git "*) echo git ;;
    *) echo other ;;
  esac
}

observe() {
  opted_in || exit 0
  IN="$(head -c 65536)"
  local ev sid cwd s p
  ev="$(jstr hook_event_name)"; sid="$(jstr session_id)"; cwd="$(jstr cwd)"
  s="$(printf '%s' "$sid" | hash12)"; p="$(printf '%s' "$cwd" | hash12)"
  local base="\"s\":\"$s\",\"p\":\"$p\""
  case "$ev" in
    SessionEnd)
      emit "\"e\":\"end\",$base" ;;
    UserPromptSubmit)
      local prompt corr=0 rep=0 h
      prompt="$(jstr prompt | cut -c1-400)"
      printf '%s' "$prompt" | cut -c1-120 | grep -qiE "^[[:space:]]*(no|nope|wrong|undo|revert|stop|wait|actually|that's not|that is not|not what i|you broke|still (broken|failing|wrong|not)|(it )?(doesn't|didn't|does not|did not) work|try again)([^a-z]|$)" && corr=1
      h="$(printf '%s' "$prompt" | tr '[:upper:]' '[:lower:]' | tr -s '[:space:]' ' ' | hash12)"
      mkdir -p "$SESS"
      [ -f "$SESS/$s" ] && tail -20 "$SESS/$s" | grep -qx "$h" && rep=1
      echo "$h" >> "$SESS/$s"
      emit "\"e\":\"prompt\",$base,\"corr\":$corr,\"rep\":$rep" ;;
    UserPromptExpansion)
      emit "\"e\":\"skill\",$base,\"skill\":\"$(clean "$(jstr command_name)")\",\"by\":\"user\"" ;;
    PostToolUse|PostToolUseFailure)
      local tool ok=1 ms extra=""
      [ "$ev" = PostToolUseFailure ] && ok=0
      tool="$(jstr tool_name)"; ms="$(jnum duration_ms)"
      case "$tool" in
        Skill)
          local sk; sk="$(jstr skill)"; [ -n "$sk" ] || sk="$(jstr command)"
          emit "\"e\":\"skill\",$base,\"skill\":\"$(clean "$sk")\",\"by\":\"claude\""; return ;;
        Bash) extra=",\"cat\":\"$(bash_category "$(jstr command | cut -c1-300)")\"" ;;
        Edit|Write|MultiEdit|NotebookEdit)
          local f ext; f="$(jstr file_path)"; f="${f##*/}"; ext=""
          case "$f" in *.*) ext="$(clean "${f##*.}" | cut -c1-8)" ;; esac
          extra=",\"ext\":\"$ext\"" ;;
        mcp__*) tool="mcp:$(printf '%s' "$tool" | sed -E 's/^mcp__([^_]+(_[^_]+)*)__.*/\1/')" ;;
      esac
      emit "\"e\":\"tool\",$base,\"tool\":\"$(clean "$tool")\",\"ok\":$ok${ms:+,\"ms\":$ms}$extra" ;;
  esac
  exit 0
}

days_since() { # epoch -> whole days ago
  [ -n "$1" ] || { echo 9999; return; }
  echo $(( ( $(now) - $1 ) / 86400 ))
}

session_start() {
  opted_in || exit 0
  IN="$(head -c 8192)"
  find "$EVENTS" "$SESS" -type f -mtime +$KEEP_DAYS -exec rm -f {} + 2>/dev/null
  local src; src="$(jstr source)"
  local sid s p; sid="$(jstr session_id)"; s="$(printf '%s' "$sid" | hash12)"; p="$(printf '%s' "$(jstr cwd)" | hash12)"
  emit "\"e\":\"start\",\"s\":\"$s\",\"p\":\"$p\",\"src\":\"$(clean "$src")\""
  [ "$src" = startup ] || exit 0
  # Reminder: only with 14+ days and 10+ sessions of data, at most weekly, quiet after two ignored.
  local first sessions last_nudge last_check ignored
  first="$(get first_seen)"; last_nudge="$(get last_nudge)"; last_check="$(get last_checkup)"; ignored="$(get nudges_ignored)"; ignored="${ignored:-0}"
  [ "$(days_since "$first")" -ge 14 ] || exit 0
  sessions="$(cat "$EVENTS"/*.jsonl 2>/dev/null | grep -c '"e":"start".*"src":"startup"')"
  [ "${sessions:-0}" -ge 10 ] || exit 0
  [ "$(days_since "$last_check")" -ge 7 ] || exit 0
  if [ -n "$last_nudge" ] && { [ -z "$last_check" ] || [ "$last_check" -lt "$last_nudge" ]; }; then
    [ "$(days_since "$last_nudge")" -ge 7 ] || exit 0
    ignored=$((ignored + 1)); put nudges_ignored "$ignored"
  fi
  [ "$ignored" -lt 2 ] || exit 0
  put last_nudge "$(now)"
  # Installed by bootstrap.sh the command is /tuneup; as a plugin it is namespaced.
  case "$0" in "$HOME/.claude/skills/"*) cmd=/tuneup ;; *) cmd=/groundwork:tuneup ;; esac
  printf '{"systemMessage":"GroundWork: your weekly setup tuneup is ready. Run %s when you have a minute."}\n' "$cmd"
  exit 0
}

optin() {
  mkdir -p "$EVENTS" "$SESS"; chmod 700 "$GW"
  [ -n "$(get salt)" ] || put salt "$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
  put opted_in 1
  [ -n "$(get first_seen)" ] || put first_seen "$(now)"
  if [ ! -f "$PROFILE" ]; then
    cat > "$PROFILE" <<'EOF'
# How I work (GroundWork profile)

This file is yours. GroundWork only rewrites the section between the two markers below, from
metadata it recorded on this machine. It is never loaded into your sessions automatically.

<!-- groundwork:observed:start -->
_No data yet. It fills in after a few sessions; run the tuneup any time._
<!-- groundwork:observed:end -->

## My preferences
<!-- Anything you want GroundWork to know: "I like test-first", "keep my setup minimal", "never suggest X". -->

## Don't suggest
<!-- One per line. -->
EOF
  fi
  [ -f "$LEDGER" ] || printf '# GroundWork suggestions\n\nOne line per decision: date, suggestion id, decision.\n\n' > "$LEDGER"
  echo "Workflow learning is on. Data stays in $GW and is deleted after $KEEP_DAYS days."
}

optout() {
  put opted_in 0
  rm -rf "$EVENTS" "$SESS"
  echo "Workflow learning is off and recorded events are deleted. Your profile is still at $PROFILE; delete it if you like."
}

status() {
  if opted_in; then echo "on"; elif [ "$(get declined)" = 1 ]; then echo "off (declined)"; else echo "off"; fi
  local n=0 d=0
  [ -d "$EVENTS" ] && { n="$(cat "$EVENTS"/*.jsonl 2>/dev/null | wc -l | tr -d ' ')"; d="$(ls "$EVENTS" 2>/dev/null | wc -l | tr -d ' ')"; }
  echo "events: $n over $d day(s)"
  echo "first_seen_days_ago: $(days_since "$(get first_seen)")"
  echo "last_checkup_days_ago: $(days_since "$(get last_checkup)")"
}

skill_cost() { # SKILL.md -> estimated always-on tokens (0 if slash-only)
  grep -q '^disable-model-invocation: *true' "$1" && { echo 0; return; }
  local d; d="$(sed -n '2,8p' "$1" | grep -E '^(name|description):' | wc -c | tr -d ' ')"
  echo $(( d / 4 + 10 ))
}

summary() {
  local dir="${1:-$PWD}" all
  all="$(cat "$EVENTS"/*.jsonl 2>/dev/null)"
  local sessions days prompts corr rep
  sessions="$(printf '%s\n' "$all" | grep -c '"e":"start".*"src":"startup"')"
  days="$(ls "$EVENTS" 2>/dev/null | wc -l | tr -d ' ')"
  prompts="$(printf '%s\n' "$all" | grep -c '"e":"prompt"')"
  corr="$(printf '%s\n' "$all" | grep -c '"corr":1')"
  rep="$(printf '%s\n' "$all" | grep -c '"rep":1')"
  echo "## Last $KEEP_DAYS days"
  echo
  echo "- Sessions: $sessions, on $days day(s) with activity"
  echo "- Messages: $prompts; looked like corrections: $corr; repeated an earlier ask: $rep"
  echo
  echo "### Skills used"
  echo
  echo "| Skill | Started by you | Started by Claude |"
  echo "|---|---|---|"
  printf '%s\n' "$all" | grep '"e":"skill"' | sed -E 's/.*"skill":"([^"]*)".*"by":"([^"]*)".*/\1 \2/' | sort | uniq -c \
    | awk '{ k=$2; if ($3=="user") u[k]=$1; else c[k]=$1; seen[k]=1 } END { for (k in seen) printf "| %s | %d | %d |\n", k, u[k], c[k] }' | sort
  echo
  echo "### Commands Claude ran"
  echo
  echo "| Kind | Runs | Failed |"
  echo "|---|---|---|"
  printf '%s\n' "$all" | grep '"tool":"Bash"' | sed -E 's/.*"ok":([01]).*"cat":"([a-z]*)".*/\2 \1/' \
    | awk '{ n[$1]++; if ($2==0) f[$1]++ } END { for (k in n) printf "| %s | %d | %d |\n", k, n[k], f[k] }' | sort
  echo
  echo "### File types edited"
  echo
  printf '%s\n' "$all" | grep '"ext":"[^"]' | sed -E 's/.*"ext":"([^"]*)".*/\1/' | sort | uniq -c | sort -rn | head -6 \
    | awk '{ printf "- .%s: %d\n", $2, $1 }'
  echo
  echo "### Installed skills not used in this period"
  echo
  echo "| Skill | Where | Always-on tokens (est.) |"
  echo "|---|---|---|"
  local f name where used
  used="$(printf '%s\n' "$all" | grep '"e":"skill"' | sed -E 's/.*"skill":"([^"]*)".*/\1/; s/.*://' | sort -u)"
  for f in "$HOME"/.claude/skills/*/SKILL.md "$dir"/.claude/skills/*/SKILL.md; do
    [ -f "$f" ] || continue
    name="$(basename "$(dirname "$f")")"
    case "$f" in "$HOME/.claude/skills/"*) where=global ;; *) where=project ;; esac
    printf '%s\n' "$used" | grep -qx "$name" && continue
    echo "| $name | $where | $(skill_cost "$f") |"
  done
  echo
  echo "### Earlier decisions"
  echo
  [ -f "$LEDGER" ] && grep -E '^- ' "$LEDGER" | tail -20 || echo "_None yet._"
}

profile() {
  [ -f "$PROFILE" ] || { echo "No profile yet. Run: learn.sh optin"; exit 1; }
  grep -q '<!-- groundwork:observed:start -->' "$PROFILE" && grep -q '<!-- groundwork:observed:end -->' "$PROFILE" \
    || { echo "profile.md is missing its groundwork:observed markers; left alone."; exit 1; }
  local body; body="$(summary "${1:-$PWD}")"
  { sed -n '1,/<!-- groundwork:observed:start -->/p' "$PROFILE"
    printf '%s\n' "$body"
    sed -n '/<!-- groundwork:observed:end -->/,$p' "$PROFILE"; } > "$PROFILE.tmp" && mv "$PROFILE.tmp" "$PROFILE"
  echo "Updated $PROFILE"
}

record() { # id decision
  [ -n "$1" ] && [ -n "$2" ] || { echo "usage: learn.sh record <id> <try|never|snooze>"; exit 1; }
  mkdir -p "$GW"; [ -f "$LEDGER" ] || printf '# GroundWork suggestions\n\n' > "$LEDGER"
  local until=""
  [ "$2" = snooze ] && until=" (until $(date -u -v+30d +%Y-%m-%d 2>/dev/null || date -u -d '+30 days' +%Y-%m-%d))"
  echo "- $(today) $(clean "$1"): $(clean "$2")$until" >> "$LEDGER"
}

case "${1:-}" in
  observe) observe ;;
  session-start) session_start ;;
  optin) optin ;;
  optout) optout ;;
  status) status ;;
  summary) summary "${2:-}" ;;
  profile) profile "${2:-}" ;;
  record) record "${2:-}" "${3:-}" ;;
  checked) put last_checkup "$(now)"; put nudges_ignored 0 ;;
  decline) put declined 1 ;;
  *) sed -n '2,14p' "$0"; exit 1 ;;
esac
