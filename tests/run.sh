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

echo "Subagents"
for f in "$REPO"/extras/agents/*.md; do
  check "$(basename "$f") has name, description and model" bash -c "grep -q '^name: ' '$f' && grep -q '^description: ' '$f' && grep -q '^model: ' '$f'"
done

echo "Speed-setup templates"
T="$(mktemp -d)"
awk '/^```bash$/{f=1;next} /^```$/{if(f){exit}} f' "$REPO/skills/kickoff/speed-setup.md" > "$T/format.sh"; chmod +x "$T/format.sh"
check "format hook template passes shellcheck (if installed)" bash -c "! command -v shellcheck || shellcheck -S warning '$T/format.sh'"
P="$T/My App"; mkdir -p "$P/node_modules/.bin" "$P/src"
printf '#!/bin/sh\necho formatted >> "$4"\n' > "$P/node_modules/.bin/prettier"; chmod +x "$P/node_modules/.bin/prettier"; echo 'x' > "$P/src/a b.ts"
check "format hook formats the edited file (path with spaces)" bash -c "echo '{\"tool_input\":{\"file_path\":\"$P/src/a b.ts\"}}' | CLAUDE_PROJECT_DIR='$P' '$T/format.sh' && grep -q formatted '$P/src/a b.ts'"
check "format hook exits 0 on junk input" bash -c "echo junk | CLAUDE_PROJECT_DIR='$P' '$T/format.sh'"
check "speed-setup JSON blocks are valid (and there are 2)" node -e '
  const md = require("fs").readFileSync(process.argv[1], "utf8");
  const blocks = [...md.matchAll(/^```json\n([\s\S]*?)^```$/gm)].map(m => m[1]);
  if (blocks.length !== 2) process.exit(1);
  blocks.forEach(b => JSON.parse(b));
' "$REPO/skills/kickoff/speed-setup.md"

echo "Plugin"
check "plugin.json and marketplace.json are valid JSON" node -e 'for (const f of process.argv.slice(1)) JSON.parse(require("fs").readFileSync(f, "utf8"))' "$REPO/.claude-plugin/plugin.json" "$REPO/.claude-plugin/marketplace.json"
check "plugin version matches the latest CHANGELOG entry" bash -c "v=\$(node -p 'require(\"$REPO/.claude-plugin/plugin.json\").version'); grep -m1 '^## \\[[0-9]' '$REPO/CHANGELOG.md' | grep -qF \"[\$v]\""
check "AGENTS.md install commands match the marketplace" bash -c "m=\$(node -p 'require(\"$REPO/.claude-plugin/marketplace.json\").name'); grep -q \"claude plugin install groundwork@\$m\" '$REPO/AGENTS.md' && grep -q 'marketplace add Perc1k/GroundWork' '$REPO/AGENTS.md'"
check "README hero graphics and plugin icon exist" bash -c "test -s '$REPO/assets/hero-light.svg' && test -s '$REPO/assets/hero-dark.svg' && test -s '$REPO/.claude-plugin/icon.png' && grep -q 'assets/hero-dark.svg' '$REPO/README.md'"
check "no bin/ folder (it would put files on Claude's PATH and block claude.ai installs)" test ! -e "$REPO/bin"
check "plugin agents/ holds only the reviewer (Explore stays opt-in)" bash -c "[ \"\$(ls '$REPO/agents')\" = reviewer.md ]"
check "claude plugin validate passes (if the CLI is installed)" bash -c "! command -v claude >/dev/null || (cd /tmp && claude plugin validate '$REPO' 2>&1 | grep -q 'Validation passed')"

echo "Context layer"
CC="$REPO/skills/kickoff/context-check.sh"
CX="$(mktemp -d)"; mkdir -p "$CX/src" "$CX/.claude/rules"
printf '{\n  "scripts": {\n    "test": "vitest"\n  }\n}\n' > "$CX/package.json"
printf '# X\n- Test: `npm test`\n- Lint: `npm run lint`\n- Brief: `PROJECT_BRIEF.md`\n- Code: `src/`\n- Placeholder: `<command>`\n' > "$CX/CLAUDE.md"
check "context-check flags a missing script and a missing file" bash -c "out=\$('$CC' '$CX'); [ \$? -eq 1 ] && echo \"\$out\" | grep -q 'no \"lint\" script' && echo \"\$out\" | grep -q 'PROJECT_BRIEF.md' && ! echo \"\$out\" | grep -q 'src/'"
touch "$CX/PROJECT_BRIEF.md"; sed -i.bak 's/npm run lint/npm test/' "$CX/CLAUDE.md"
check "context-check passes a true, small CLAUDE.md" "$CC" "$CX"
for i in $(seq 1 120); do echo "line $i" >> "$CX/CLAUDE.md"; done
check "context-check warns past 100 lines without failing" bash -c "out=\$('$CC' '$CX'); [ \$? -eq 0 ] && echo \"\$out\" | grep -q 'over the 100-line budget'"
for i in $(seq 1 100); do echo "line $i" >> "$CX/CLAUDE.md"; done
check "context-check fails past 200 lines" bash -c "! '$CC' '$CX' >/dev/null"
printf -- '---\npaths:\n  - "src/**"\n---\nUse `src/`.\n' > "$CX/.claude/rules/ui.md"
check "path-scoped rules don't count toward the always-loaded budget" bash -c "head -3 '$CX/CLAUDE.md' > '$CX/C2' && mv '$CX/C2' '$CX/CLAUDE.md' && '$CC' '$CX' | grep -q 'across: CLAUDE.md\$'"
check "CLAUDE.md template has managed blocks and compact instructions" bash -c "grep -q 'groundwork:commands:start' '$REPO/skills/kickoff/claude-project-template.md' && grep -q '## Compact instructions' '$REPO/skills/kickoff/claude-project-template.md' && [ \$(wc -l < '$REPO/skills/kickoff/claude-project-template.md') -le 60 ]"
check "no skill or agent points at docs/MAP.md" bash -c "! grep -rq 'docs/MAP.md' '$REPO/skills' '$REPO/extras' '$REPO/CLAUDE.global.md'"
check "kickoff, retrofit and launch reach context-check" bash -c "for d in kickoff retrofit launch; do [ -x '$REPO'/skills/\$d/context-check.sh ] || exit 1; done; [ -x '$REPO/scripts/context-check' ]"

echo "Workflow learner"
LS="$REPO/skills/tuneup/learn.sh"
LH="$(mktemp -d)/gw"
ev() { printf '%s' "$1" | GROUNDWORK_LEARN_HOME="$LH" "$LS" observe; }
ev '{"session_id":"a","cwd":"/p","hook_event_name":"PostToolUse","tool_name":"Read"}'
check "learner records nothing until opted in" bash -c "[ ! -e '$LH/events' ]"
GROUNDWORK_LEARN_HOME="$LH" "$LS" optin >/dev/null
ev '{"session_id":"a","cwd":"/Users/me/secret-proj","hook_event_name":"UserPromptSubmit","prompt":"No, wrong. My token is ghp_ABC123secret"}'
ev '{"session_id":"a","cwd":"/Users/me/secret-proj","hook_event_name":"PostToolUseFailure","tool_name":"Bash","tool_input":{"command":"npx vitest run src/payroll.test.ts"},"error":"x"}'
ev '{"session_id":"a","cwd":"/Users/me/secret-proj","hook_event_name":"PostToolUse","tool_name":"Edit","tool_input":{"file_path":"/Users/me/secret-proj/Salary.tsx"}}'
ev '{"session_id":"a","cwd":"/p","hook_event_name":"PostToolUse","tool_name":"Skill","tool_input":{"skill":"tdd"}}'
check "learner stores no message text, paths, commands or project names" bash -c "! grep -rqE 'ghp_|wrong|payroll|Salary|secret-proj|/Users' '$LH'"
check "learner records a correction, a failed test run, a file type and a skill" bash -c "cat '$LH'/events/*.jsonl | grep -q '\"corr\":1' && cat '$LH'/events/*.jsonl | grep -q '\"ok\":0.*\"cat\":\"test\"' && cat '$LH'/events/*.jsonl | grep -q '\"ext\":\"tsx\"' && cat '$LH'/events/*.jsonl | grep -q '\"skill\":\"tdd\",\"by\":\"claude\"'"
check "learner hook always exits 0, even on junk input" bash -c "echo 'not json' | GROUNDWORK_LEARN_HOME='$LH' '$LS' observe"
check "no reminder before 14 days and 10 sessions" bash -c "[ -z \"\$(echo '{\"session_id\":\"b\",\"cwd\":\"/p\",\"source\":\"startup\"}' | GROUNDWORK_LEARN_HOME='$LH' '$LS' session-start)\" ]"
sed -i.bak 's/^first_seen=.*/first_seen=1000000000/' "$LH/state"
for i in $(seq 1 10); do echo "{\"session_id\":\"s$i\",\"cwd\":\"/p\",\"source\":\"startup\"}" | GROUNDWORK_LEARN_HOME="$LH" "$LS" session-start >/dev/null; done
check "reminder shown once data is enough, then not again within a week" bash -c "rm -f '$LH/state.bak'; sed -i.bak '/^last_nudge=/d' '$LH/state'; a=\$(echo '{\"session_id\":\"z\",\"cwd\":\"/p\",\"source\":\"startup\"}' | GROUNDWORK_LEARN_HOME='$LH' '$LS' session-start); b=\$(echo '{\"session_id\":\"y\",\"cwd\":\"/p\",\"source\":\"startup\"}' | GROUNDWORK_LEARN_HOME='$LH' '$LS' session-start); echo \"\$a\" | grep -q '/groundwork:tuneup' && [ -z \"\$b\" ]"
check "reminder goes quiet after being ignored twice" bash -c "sed -i.bak '/^last_nudge=/d; /^nudges_ignored=/d; /^last_checkup=/d' '$LH/state'; printf 'last_nudge=1000000000\\nnudges_ignored=1\\n' >> '$LH/state'; [ -z \"\$(echo '{\"session_id\":\"x\",\"cwd\":\"/p\",\"source\":\"startup\"}' | GROUNDWORK_LEARN_HOME='$LH' '$LS' session-start)\" ]"
printf 'I like test-first.\n' >> "$LH/profile.md"
check "profile refresh keeps the user's own sections" bash -c "GROUNDWORK_LEARN_HOME='$LH' '$LS' profile /nonexistent >/dev/null && grep -q 'I like test-first.' '$LH/profile.md' && grep -q '### Skills used' '$LH/profile.md'"
check "a snoozed suggestion records a date 30 days out" bash -c "GROUNDWORK_LEARN_HOME='$LH' '$LS' record ui-pass snooze && grep -qE 'ui-pass: snooze \\(until [0-9]{4}-[0-9]{2}-[0-9]{2}\\)' '$LH/recommendations.md'"
check "opting out deletes recorded events" bash -c "GROUNDWORK_LEARN_HOME='$LH' '$LS' optout >/dev/null && [ ! -e '$LH/events' ] && GROUNDWORK_LEARN_HOME='$LH' '$LS' status | grep -qx off"
check "plugin hooks.json is valid and points at the learner" node -e "const h=require('$REPO/hooks/hooks.json').hooks; const n=Object.values(h).flat().flatMap(g=>g.hooks).filter(x=>x.command.endsWith('/skills/tuneup/learn.sh')).length; if(n!==6) process.exit(1)"
check "tuneup is slash-only" grep -q '^disable-model-invocation: true' "$REPO/skills/tuneup/SKILL.md"
check "no skill reuses a Claude Code built-in command name" bash -c "for d in '$REPO'/skills/*/; do case \$(basename \"\$d\") in doctor|checkup|skill-doctor|review|code-review|security-review|init|memory|config|status|usage|cost|context|compact|clear|resume|plugin|agents|hooks|mcp|permissions|model|help|login|logout|export|rewind|statusline|add-dir|bug|feedback) exit 1 ;; esac; done"
check "installed by bootstrap, the reminder names /tuneup" bash -c "T=\$(mktemp -d); mkdir -p \$T/.claude/skills \$T/lh; ln -s '$REPO/skills/tuneup' \$T/.claude/skills/tuneup; GROUNDWORK_LEARN_HOME=\$T/lh HOME=\$T \$T/.claude/skills/tuneup/learn.sh optin >/dev/null; printf 'first_seen=1000000000\\n' >> \$T/lh/state; for i in 1 2 3 4 5 6 7 8 9 10 11; do echo '{\"session_id\":\"s'\$i'\",\"cwd\":\"/p\",\"source\":\"startup\"}' | GROUNDWORK_LEARN_HOME=\$T/lh HOME=\$T \$T/.claude/skills/tuneup/learn.sh session-start; done | grep -q 'Run /tuneup '"
check "upgrade moves old checkup learner hooks to tuneup" bash -c "T=\$(mktemp -d); mkdir -p \$T/.claude; printf '{\"hooks\":{\"PostToolUse\":[{\"hooks\":[{\"type\":\"command\",\"command\":\"\\\\\"\$T/.claude/skills/checkup/learn.sh\\\\\" observe\"}]}]}}' > \$T/.claude/settings.json; HOME=\$T '$REPO/bootstrap.sh' >/dev/null 2>&1; ! grep -q 'checkup/learn.sh' \$T/.claude/settings.json && grep -q 'tuneup/learn.sh' \$T/.claude/settings.json && node -e 'JSON.parse(require(\"fs\").readFileSync(process.argv[1]))' \$T/.claude/settings.json"
check "Claude Code's own checks are pointed to, not run" bash -c "grep -q 'prompt-audit' '$REPO/skills/kickoff/context-layer.md' && grep -q 'prompt-audit' '$REPO/skills/launch/SKILL.md' && grep -q 'skill-doctor' '$REPO/skills/tuneup/SKILL.md' && grep -q \"don't start them\" '$REPO/skills/kickoff/context-layer.md'"

echo "Independent reviewer"
RV="$REPO/agents/reviewer.md"
check "reviewer is read-only (no Edit or Write tools)" bash -c "grep -q '^name: reviewer' '$RV' && grep -q '^tools: ' '$RV' && ! grep -E '^tools: ' '$RV' | grep -qE 'Edit|Write'"
check "reviewer looks for weakened checks and returns a verdict" bash -c "grep -q '@ts-ignore' '$RV' && grep -q -- '--no-verify' '$RV' && grep -q 'Verdict: PASS | CHANGES REQUESTED' '$RV' && grep -q 'ignore it' '$RV'"
check "craft requires review and forbids dismissing findings alone" bash -c "grep -q '## Independent review' '$REPO/skills/craft/SKILL.md' && grep -q 'may not dismiss it yourself' '$REPO/skills/craft/SKILL.md' && grep -q \"Don't\\*\\* include your summary\" '$REPO/skills/craft/SKILL.md'"
check "feature mode and launch run the independent review" bash -c "grep -q 'independent review' '$REPO/skills/kickoff/feature-mode.md' && grep -q 'independent review' '$REPO/skills/launch/SKILL.md'"
HR="$(mktemp -d)"; mkdir -p "$HR/.claude"
check "bootstrap links the reviewer subagent" bash -c "HOME='$HR' '$REPO/bootstrap.sh' >/dev/null 2>&1; [ -L '$HR/.claude/agents/reviewer.md' ]"
check "plugin mode leaves the reviewer to the plugin" bash -c "HOME='$HR' '$REPO/bootstrap.sh' --plugin >/dev/null 2>&1; [ ! -e '$HR/.claude/agents/reviewer.md' ]"
HR2="$(mktemp -d)"; mkdir -p "$HR2/.claude/agents"; echo mine > "$HR2/.claude/agents/reviewer.md"
check "an existing reviewer agent is left alone" bash -c "HOME='$HR2' '$REPO/bootstrap.sh' >/dev/null 2>&1; grep -qx mine '$HR2/.claude/agents/reviewer.md'"

echo "Feature mode and launch"
check "kickoff routes to feature mode" bash -c "grep -q 'feature-mode.md' '$REPO/skills/kickoff/SKILL.md' && test -s '$REPO/skills/kickoff/feature-mode.md' && test -s '$REPO/skills/kickoff/feature-brief-template.md'"
check "launch never acts on production without a go-ahead" grep -q "Never deploy, push to production" "$REPO/skills/launch/SKILL.md"
check "skill descriptions fit the 1024-character limit" bash -c "for f in '$REPO'/skills/*/SKILL.md; do d=\$(grep -m1 '^description: ' \"\$f\" | cut -c14-); [ \${#d} -le 1024 ] || exit 1; done"

# Fake upstream: a skill repo with one pinned skill, then unrelated and related commits.
UP="$(mktemp -d)"; mkdir -p "$UP/me/skills"
( cd "$UP/me/skills" && git init -q && git config user.email t@t && git config user.name t \
  && mkdir -p skills/tidy other && printf -- '---\nname: tidy\ndescription: x\n---\nbody\n' > skills/tidy/SKILL.md \
  && echo a > other/README && git add -A && git commit -qm one )
PIN="$(git -C "$UP/me/skills" rev-parse HEAD)"
DL="$(mktemp -d)"; cp -R "$REPO/." "$DL/"; printf 'me/skills tidy %s\n' "$PIN" > "$DL/skills.lock"
drift() { GROUNDWORK_GIT_BASE="$UP" "$DL/bootstrap.sh" --diff-lock 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; }
check "drift: pinned commit reads as up to date" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'tidy: up to date'"
( cd "$UP/me/skills" && echo b >> other/README && git commit -qam unrelated )
check "drift: unrelated upstream commits don't count" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'tidy: unchanged'"
( cd "$UP/me/skills" && echo more >> skills/tidy/SKILL.md && git commit -qam related )
check "drift: a change to the skill's folder is reported" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'tidy: 1 file(s) changed in skills/tidy'"
( cd "$UP/me/skills" && git mv skills/tidy skills/neat && git commit -qm move )
check "drift: a skill found by its name after a move is reported" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'tidy: .*changed in skills/neat'"
( cd "$UP/me/skills" && mkdir -p .agents/skills/neat .claude/skills/neat && cp skills/neat/SKILL.md .agents/skills/neat/ && cp skills/neat/SKILL.md .claude/skills/neat/ && git add -A && git commit -qm copies )
PIN2="$(git -C "$UP/me/skills" rev-parse HEAD)"; printf 'me/skills neat %s\n' "$PIN2" > "$DL/skills.lock"
( cd "$UP/me/skills" && echo x >> .claude/skills/neat/SKILL.md && git commit -qam "change only one copy" )
check "drift: a change to any copy of a skill is reported, not only the first" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'neat: 1 file(s) changed in'"
mkdir -p "$UP/me/skills/tests/fixture/neat" && ( cd "$UP/me/skills" && git reset -q --hard "$PIN2" && cp skills/neat/SKILL.md tests/fixture/neat/ && git add -A && git commit -qm fixture )
check "drift: test fixtures don't count as copies" bash -c "$(declare -f drift); UP='$UP' DL='$DL'; drift | grep -q 'neat: unchanged'"
check "installs skip skills CLI usage tracking" bash -c "grep -q 'claude-code -y --no-telemetry' '$REPO/bootstrap.sh' && grep -q 'find <query> --no-telemetry' '$REPO/skills/shop/SKILL.md' && grep -q 'claude-code -y --no-telemetry' '$REPO/skills/shop/SKILL.md'"
check "drift: an unreachable repo is a warning, not a crash" bash -c "GROUNDWORK_GIT_BASE=/nonexistent '$DL/bootstrap.sh' --diff-lock 2>&1 | grep -q \"couldn't reach\""
check "README team settings block is valid JSON naming the marketplace" node -e "
const t=require('fs').readFileSync('$REPO/README.md','utf8');
const m=t.split('#### For a team')[1].match(/\\\`\\\`\\\`json\\n([\\s\\S]*?)\\\`\\\`\\\`/);
const j=JSON.parse(m[1]); const mk=require('$REPO/.claude-plugin/marketplace.json');
if(!j.extraKnownMarketplaces[mk.name]||j.extraKnownMarketplaces[mk.name].source.repo!=='Perc1k/GroundWork'||!j.enabledPlugins['groundwork@'+mk.name]) process.exit(1)"
check "docs name the path bootstrap links newproject into" bash -c "! grep -rn '\\.local/scripts' '$REPO/README.md' '$REPO/SECURITY.md' '$REPO/AGENTS.md'"
check "README lists every GroundWork skill bootstrap links" bash -c "for d in '$REPO'/skills/*/; do n=\$(basename \"\$d\"); grep -q \"\\\`\$n\\\`\" '$REPO/README.md' || exit 1; done"
check "retrofit asks how much to do and defaults to a light touch" bash -c "grep -q 'How much should GroundWork do here' '$REPO/skills/retrofit/SKILL.md' && grep -q 'Light setup.*recommended' '$REPO/skills/retrofit/SKILL.md' && grep -q 'Keep what you have' '$REPO/skills/retrofit/SKILL.md'"
check "shop never removes a skill without an explicit yes" grep -q "Never remove a skill" "$REPO/skills/shop/SKILL.md"
check "security audit covers every pinned skill at its pinned commit" bash -c "grep -v '^#' '$REPO/skills.lock' | grep . | while read -r a b c d; do case \"\$a\" in design|needs-ast-grep) s=\$c; h=\$d;; *) s=\$b; h=\$c;; esac; grep -q \"^| \\*\\*\$s\\*\\* |\\|^| \$s |\" '$REPO/research/10-security-audit.md' || exit 1; grep -q \"@ \${h:0:7} |\" '$REPO/research/10-security-audit.md' || exit 1; done"
check "drift workflow matches the check's wording" bash -c "grep -q 'changed in|removed or moved' '$REPO/.github/workflows/pin-drift.yml'"

echo "Lockfile"
check "skills.lock entries all have 40-char commit SHAs" bash -c "grep -vE '^\s*(#|$)' '$REPO/skills.lock' | awk '{print \$NF}' | grep -vqE '^[0-9a-f]{40}$' && exit 1 || exit 0"

echo "Install"
H="$(fresh_home)"
printf '# My notes\nnever push to main\n' > "$H/.claude/CLAUDE.md"
echo '{"model":"opus","hooks":{"PreToolUse":[]}}' > "$H/.claude/settings.json"
check "bootstrap --hook --fast-explore succeeds" bootstrap "$H" --hook --fast-explore
check "Explore subagent linked" test -L "$H/.claude/agents/Explore.md"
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
check "--all leaves --fast-explore opt-in" bash -c "grep -E '^ *--all\\)' '$REPO/bootstrap.sh' | grep -vq want_agents"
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
check "plugin-only install: nudge names /groundwork:kickoff" bash -c "F=\$(mktemp -d); echo '{\"source\":\"startup\"}' | HOME=\"\$F\" CLAUDE_PROJECT_DIR='$E' '$REPO/hooks/session-start.sh' | grep -q '/groundwork:kickoff'"
check "empty folder on startup: offers kickoff" bash -c "echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook' | grep -q kickoff"
check "empty folder on resume: silent" bash -c "test -z \"\$(echo '{\"source\":\"resume\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook')\""
check "folder with CLAUDE.md: silent" bash -c "touch '$E/CLAUDE.md'; test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook')\""
check "GroundWork repo itself: silent" bash -c "test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR='$REPO' '$hook')\""
F="$(mktemp -d)"  # an empty home folder: the only reason to stay silent is that it's $HOME
check "home folder: silent" bash -c "test -z \"\$(echo '{\"source\":\"startup\"}' | HOME='$F' CLAUDE_PROJECT_DIR='$F' '$REPO/hooks/session-start.sh')\""
check "no stdin: still exits 0" bash -c "HOME='$H' CLAUDE_PROJECT_DIR='$E' '$hook' </dev/null"
check "path with spaces: hook runs" bash -c "S='$(mktemp -d)/My Projects'; mkdir -p \"\$S\"; echo '{\"source\":\"startup\"}' | HOME='$H' CLAUDE_PROJECT_DIR=\"\$S\" sh -c '\"$hook\"' | grep -q kickoff"

echo "newproject"
check "refuses bad names" bash -c "! HOME='$H' '$REPO/scripts/newproject' 'bad name'"
check "--github refused without GITHUB_USER" bash -c "! HOME='$H' PATH='/usr/bin:/bin' '$REPO/scripts/newproject' gw-test --github"

echo "Plugin mode"
H6="$(fresh_home)"
check "bootstrap --plugin succeeds" bootstrap "$H6"
check "--plugin removes linked skill copies" bash -c "HOME='$H6' '$REPO/bootstrap.sh' --plugin >/dev/null && test ! -e '$H6/.claude/skills/kickoff' && grep -q groundwork:start '$H6/.claude/CLAUDE.md'"

echo "Uninstall"
check "uninstall succeeds" bootstrap "$H" --uninstall
check "skill links removed" test ! -e "$H/.claude/skills/kickoff"
check "block removed, notes kept" bash -c "! grep -q groundwork:start '$H/.claude/CLAUDE.md' && grep -q 'never push to main' '$H/.claude/CLAUDE.md'"
check "hook entry removed, other settings kept" bash -c "! grep -q groundwork '$H/.claude/settings.json' && grep -q opus '$H/.claude/settings.json'"
check "newproject removed" test ! -e "$H/.local/bin/newproject"
check "Explore subagent removed" test ! -e "$H/.claude/agents/Explore.md"
H5="$(fresh_home)"; mkdir -p "$H5/.claude/agents"; echo "mine" > "$H5/.claude/agents/Explore.md"
check "existing Explore agent left alone" bash -c "HOME='$H5' '$REPO/bootstrap.sh' --fast-explore >/dev/null; grep -q mine '$H5/.claude/agents/Explore.md'"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
