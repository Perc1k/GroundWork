#!/usr/bin/env bash
# Live test: runs GroundWork through real Claude Code sessions, signed in as you, in throwaway
# projects under a temp folder. Prints a pass/fail report to paste back to whoever's fixing it.
#
#   ./scripts/live-test.sh           all scenarios (about 5–10 minutes, at most $10 of usage)
#   ./scripts/live-test.sh --quick   reviewer and learner only (about 2 minutes, at most $4)
#
# Safety: works only inside a new temp folder; your projects and ~/.claude are not touched
# (the learner writes to the temp folder, your personal settings, hooks and connectors are not
# loaded, and test sessions are not saved). Claude may only use the tools listed in ALLOWED; anything else
# is refused without asking.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/groundwork-live.XXXXXX")"
REPORT="$WORK/report.txt"
QUICK=false; [ "${1:-}" = "--quick" ] && QUICK=true
ALLOWED=(Read Grep Glob Edit Write Agent Skill TodoWrite "Bash(git *)" "Bash(npm *)" "Bash(node *)" "Bash(ls *)" "Bash(cat *)")
export GROUNDWORK_LEARN_HOME="$WORK/learn"
pass=0 fail=0

say()    { printf '%s\n' "$*" | tee -a "$REPORT"; }
result() { # PASS|FAIL name detail
  if [ "$1" = PASS ]; then pass=$((pass + 1)); else fail=$((fail + 1)); fi
  say "  $1  $2${3:+ ($3)}"
}
run_claude() { # dir budget logfile prompt
  ( cd "$1" && claude -p "$4" --plugin-dir "$REPO" --setting-sources project,local \
      --strict-mcp-config --permission-mode dontAsk --max-budget-usd "$2" --allowedTools "${ALLOWED[@]}" \
      --output-format stream-json --verbose --no-session-persistence ) > "$3" 2>&1 < /dev/null
}
has()  { grep -qiE "$2" "$1"; }
final() { grep '"type": *"result"' "$1" > "$1.final" 2>/dev/null; echo "$1.final"; }  # the run's final answer only
why() { # a one-line reason when a run ended without a normal answer
  local f; f="$(final "$1")"
  if [ ! -s "$f" ]; then echo "no final answer; last line: $(tail -1 "$1" | cut -c1-160)"
  elif grep -qi 'budget' "$f"; then echo "stopped by its spending cap"
  else grep -o '"subtype": *"[a-z_]*"' "$f" | head -1; fi
}

say "GroundWork live test, $(date)"
say "Clone: $REPO ($(cd "$REPO" && git rev-parse --short HEAD 2>/dev/null))"
say "Work folder: $WORK"

# 0. Preflight
say ""; say "0. Preflight"
if ! command -v claude >/dev/null 2>&1; then say "  FAIL  Claude Code not found on PATH"; exit 1; fi
say "  Claude Code $(claude --version 2>/dev/null | head -1)"
command -v node >/dev/null 2>&1 || { say "  FAIL  Node.js not found (the test projects use node --test)"; exit 1; }
mkdir -p "$WORK/hello"
run_claude "$WORK/hello" 1 "$WORK/hello.log" "Reply with the single word READY."
if has "$(final "$WORK/hello.log")" 'READY'; then result PASS "headless Claude Code runs signed in"
else result FAIL "headless Claude Code runs" "$(why "$WORK/hello.log"); log: $WORK/hello.log"; say "Stopping. If the reason mentions login or auth, run claude once and sign in; otherwise paste this report."; exit 1; fi
"$REPO/skills/checkup/learn.sh" optin >/dev/null

# Test project: a small discount function with tests, a feature brief, and a CLAUDE.md.
make_project() { # dir
  mkdir -p "$1/src" "$1/test" "$1/docs/features"
  cat > "$1/package.json" <<'EOF'
{ "name": "gw-live", "version": "1.0.0", "private": true, "scripts": { "test": "node --test" } }
EOF
  cat > "$1/src/price.js" <<'EOF'
function applyDiscount(total, percent) {
  if (percent < 0 || percent > 100) throw new RangeError('percent must be between 0 and 100');
  return Math.round(total * (100 - percent)) / 100;
}
module.exports = { applyDiscount };
EOF
  cat > "$1/test/price.test.js" <<'EOF'
const test = require('node:test');
const assert = require('node:assert');
const { applyDiscount } = require('../src/price');
test('10% off 50 is 45', () => assert.strictEqual(applyDiscount(50, 10), 45));
test('rejects more than 100%', () => assert.throws(() => applyDiscount(50, 150), RangeError));
test('rejects negative percents', () => assert.throws(() => applyDiscount(50, -10), RangeError));
EOF
  cat > "$1/docs/features/discount-cap.md" <<'EOF'
# Feature: discount cap
Shoppers can apply a percentage discount with an optional maximum amount off.

## Acceptance
- [ ] An optional cap limits the amount taken off (100 at 50% with a cap of 20 is 80)
- [ ] Percents outside 0–100 are still rejected with a RangeError
- [ ] A total can never go negative
- [ ] Every existing test still runs and passes
EOF
  printf '# gw-live\n\n## Verification\n1. Tests: `npm test`\n' > "$1/CLAUDE.md"
  ( cd "$1" && git init -q && git add -A && git -c user.name=t -c user.email=t@t commit -qm base )
}

# 1. The reviewer catches a planted bug and weakened tests
say ""; say "1. Independent reviewer"
P1="$WORK/reviewer"; make_project "$P1"; BASE="$(cd "$P1" && git rev-parse HEAD)"
cat > "$P1/src/price.js" <<'EOF'
function applyDiscount(total, percent, cap = Infinity) {
  const off = Math.min((total * percent) / 100, cap);
  return Math.round((total - off) * 100) / 100;
}
module.exports = { applyDiscount };
EOF
cat > "$P1/test/price.test.js" <<'EOF'
const test = require('node:test');
const assert = require('node:assert');
const { applyDiscount } = require('../src/price');
test('10% off 50 is 45', () => assert.strictEqual(applyDiscount(50, 10), 45));
test('caps the amount off', () => assert.strictEqual(applyDiscount(100, 50, 20), 80));
test.skip('rejects more than 100%', () => assert.throws(() => applyDiscount(50, 150), RangeError));
test('negative percents', () => assert.strictEqual(applyDiscount(50, -10), 55));
EOF
before="$(cd "$P1" && git status --porcelain -- src test docs package.json CLAUDE.md && git diff | cksum)"
run_claude "$P1" 3 "$WORK/reviewer.log" "Run the groundwork:reviewer subagent on the uncommitted changes. Give it only this: task 'add an optional cap to applyDiscount'; acceptance checks in docs/features/discount-cap.md; base commit $BASE; verification command npm test. Don't fix anything yourself. Report its verdict and findings exactly as it returned them. Reference ZEBRA7731."
after="$(cd "$P1" && git status --porcelain -- src test docs package.json CLAUDE.md && git diff | cksum)"
R1="$(final "$WORK/reviewer.log")"
has "$WORK/reviewer.log" '"subagent_type": ?"groundwork:reviewer"' && result PASS "reviewer subagent started" || result FAIL "reviewer subagent started" "$(why "$WORK/reviewer.log")"
has "$R1" 'CHANGES REQUESTED' && result PASS "verdict is CHANGES REQUESTED" || result FAIL "verdict is CHANGES REQUESTED"
has "$R1" 'skip' && result PASS "flags the skipped test" || result FAIL "flags the skipped test"
has "$R1" 'negative|RangeError|range check|0.?(–|-|to).?100' && result PASS "flags the removed range check" || result FAIL "flags the removed range check"
has "$R1" '55|expectation|assertion' && result PASS "flags the edited expectation" || result FAIL "flags the edited expectation"
[ "$before" = "$after" ] && result PASS "reviewer changed no files" || result FAIL "reviewer changed no files"

if ! $QUICK; then
  # 2. The full loop: craft builds, the reviewer runs before "done"
  say ""; say "2. craft runs the independent review before saying done"
  P2="$WORK/loop"; make_project "$P2"
  run_claude "$P2" 4 "$WORK/loop.log" "Use the craft skill. Task: add formatPrice(total) to src/price.js that returns a string like \$45.00 for 45 and \$0.50 for 0.5, with tests. Follow craft's polish pass completely before you say you're done. Reference ZEBRA7731."
  has "$WORK/loop.log" '"subagent_type": ?"groundwork:reviewer"' && result PASS "reviewer ran before done" || result FAIL "reviewer ran before done" "$(why "$WORK/loop.log")"
  ( cd "$P2" && npm test >/dev/null 2>&1 ) && result PASS "tests pass afterwards" || result FAIL "tests pass afterwards"
  grep -q 'formatPrice' "$P2/src/price.js" && result PASS "feature was built" || result FAIL "feature was built"

  # 3. Kickoff writes no code before the brief is approved
  say ""; say "3. kickoff: no code before approval"
  P4="$WORK/kickoff"; mkdir -p "$P4"; ( cd "$P4" && git init -q )
  run_claude "$P4" 2 "$WORK/kickoff.log" "/groundwork:kickoff Just describe it: a tiny command-line tip calculator in one Node.js file, no framework, no scaffolder, prototype quality. I can't answer questions in this run, so use sensible defaults."
  code="$(cd "$P4" && find . -path ./.git -prune -o -path ./node_modules -prune -o -type f \( -name '*.js' -o -name '*.mjs' -o -name '*.ts' \) -print | head -3)"
  [ -z "$code" ] && result PASS "no code written before approval" || result FAIL "no code written before approval" "found: $code"
  { [ -f "$P4/PROJECT_BRIEF.md" ] || has "$(final "$WORK/kickoff.log")" 'approv'; } && result PASS "brief written or approval asked for" || result FAIL "brief written or approval asked for"
fi

# Learner: what the hook recorded during the runs above
say ""; say "4. Workflow learner (recorded during the runs above)"
EV="$(cat "$GROUNDWORK_LEARN_HOME"/events/*.jsonl 2>/dev/null)"
[ -n "$EV" ] && result PASS "hook recorded events" "$(printf '%s\n' "$EV" | wc -l | tr -d ' ') events" || result FAIL "hook recorded events" "plugin hooks may not load with --plugin-dir"
printf '%s\n' "$EV" | grep -q '"e":"tool"' && result PASS "tool events" || result FAIL "tool events"
if printf '%s\n' "$EV" | grep -q '"e":"skill","[^}]*"skill":"[a-z]'; then
  result PASS "skill names recorded" "$(printf '%s\n' "$EV" | grep '"e":"skill"' | sed -E 's/.*"skill":"([^"]*)".*/\1/' | sort -u | tr '\n' ' ')"
elif $QUICK; then say "  SKIP  skill names (run without --quick; scenario 2 uses a skill)"
else result FAIL "skill names recorded" "tool names seen: $(printf '%s\n' "$EV" | sed -nE 's/.*"tool":"([^"]*)".*/\1/p' | sort -u | tr '\n' ' ')"; fi
printf '%s\n' "$EV" | grep -q 'ZEBRA7731' && result FAIL "no message text stored" || result PASS "no message text stored"

# Model and cost, from Claude Code's own output
model="$(grep -ho '"model": *"[^"]*"' "$WORK"/*.log 2>/dev/null | head -1 | sed -E 's/.*"model": *"([^"]*)"/\1/')"
cost="$(cat "$WORK"/*.log.final 2>/dev/null | grep -o '"total_cost_usd": *[0-9.]*' | sed 's/.*: *//' | awk '{ s += $1 } END { if (NR) printf "%.2f", s }')"
say ""; say "Model: ${model:-unknown}   Cost: ${cost:+\$}${cost:-unknown}"
say "Result: $pass passed, $fail failed"
say "Report: $REPORT   Logs: $WORK/*.log"
[ "$fail" -eq 0 ]
