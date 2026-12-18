# 6. Colleague-readiness and professional repo standards

**Verdict: Not ready to send yet.** It's close: about half a day of fixes. Today it reads as one person's dotfiles. A colleague can't tell what it changes on their machine, can't undo it cleanly, and has to edit tracked files to use it at all.

## BLOCKER

**B1. Personal identity is hard-coded in tracked files** (VERIFIED)
- `config.sh:4` sets `GITHUB_USER="Perc1k"`. Because of that, `newproject --github` refuses to run for anyone else (`bin/newproject:36-39`).
- `CLAUDE.global.md:21` says "I'm a product designer", and `:27` says "My personal GitHub is the only one for side projects". The installer writes this into *every* session of every project the colleague opens, work repos included.
- `README.md:3` says "My foundation… grills me", `:24` "my GitHub… after I say yes", `:54` "Links my skills".
- The GitHub repo description is "My project launchpad…", it has no topics, and it has 0 releases (checked with `gh api repos/Perc1k/GroundWork`).
- README:79 tells forkers to edit `config.sh` and `CLAUDE.global.md`. Those are tracked files, so every later `git pull` to update will hit merge conflicts.

Fix: split shared defaults from personal settings.
```bash
# config.sh (tracked, shared defaults; don't edit, override in config.local.sh)
GITHUB_USER=""                 # empty = use whoever `gh` is signed in as, no guard
PROJECTS_DIR="$HOME/Developer"
LEAN_MODE="off"
_gw_local="$(dirname "${BASH_SOURCE[0]}")/config.local.sh"
[ -f "$_gw_local" ] && . "$_gw_local"
```
- Ship `config.local.example.sh`. Add `config.local.sh` and `CLAUDE.local.md` to `.gitignore`. In `newproject`, skip the login check when `GITHUB_USER` is empty.
- Move "Talking to me" and the GitHub-account rule out of `CLAUDE.global.md` into `CLAUDE.local.example.md`. Have `bootstrap.sh` add `CLAUDE.local.md` (if it exists) inside the same `groundwork:start/end` block.
- Rewrite the shared block in neutral voice: "When the user describes something in everyday words…".
- Change the repo description to: "A Claude Code starter kit: interview-first project kickoff, a vetted catalog of agent skills, and a one-command installer."

**B2. No "what this changes on your machine", and no way to undo it** (VERIFIED)
I ran `./bootstrap.sh --hook` against a fake HOME. It writes:
- 4 symlinks in `~/.claude/skills/`
- a block in `~/.claude/CLAUDE.md`
- `~/.local/bin/newproject`
- a SessionStart entry in `~/.claude/settings.json`
- with `--core`, 14 or more global third-party skills via `npx skills`

None of this is listed in the README. `./bootstrap.sh --uninstall` gives "Unknown option".

The backups are also not real undo. `bootstrap.sh:55` and `:133` run `cp X X.bak` on every run. Re-running (which README:60 encourages) **overwrites the pristine backup**. After my second run, `settings.json.bak` already contained the GroundWork hook.

Fix:
- Back up once, before the first change: `[ -f "$f.pre-groundwork" ] || cp "$f" "$f.pre-groundwork"`.
- Add `uninstall.sh` (or `--uninstall`). It should:
  - remove `~/.claude/skills/*` symlinks that point into `$REPO`
  - strip the marker block with the existing awk, minus the insert
  - delete the hook entry whose `command` equals `$REPO/hooks/session-start.sh` (same node snippet, `filter` instead of `push`)
  - remove `~/.local/bin/newproject`
  - *print*, not run, the `npx skills remove … -g` lines for the core skills
- Add a README table: "Files touched → how to revert".

**B3. The clone location is load-bearing, and nothing says so** (VERIFIED by reading; the effect in Claude Code is SUSPECTED)
- The skills and `newproject` are symlinks, and the hook command is an absolute path into the clone (shown in the fake-HOME `settings.json`).
- If a colleague clones into Downloads and later deletes or moves it, the skills vanish. The hook should also start erroring in every session.
- Fix: say in the install section "Keep the clone where it is; it *is* the install. Moving it? Re-run bootstrap." Have uninstall cover the hook.

## SHOULD-FIX

**S1. VS Code vs terminal, prerequisites and work laptops aren't covered** (VERIFIED: README has no mention of VS Code)
- Bootstrap and `newproject` are terminal-only (`exec claude "/kickoff"`, `newproject:53`). Once installed, though, the skills, CLAUDE.md block and hook load from `~/.claude` in both the CLI and the VS Code extension.
- Add: "Run setup once in any terminal, including VS Code's built-in one. After that, `/kickoff`, `/shop` and the rest work in the VS Code Claude panel too."
- Add a work-laptop note. Managed settings may block user hooks or global skill installs, and `--core` pulls code from about 9 third-party GitHub repos. Check your org's policy first. The base install (no flags) makes no network calls.
- Put prerequisites before the clone command, not after (README:62). Say "macOS; Linux likely works; Windows untested".

**S2. Credits don't match what gets installed** (inconsistency VERIFIED; provenance SUSPECTED, because I couldn't reach either repo from here)
README:89 credits "Lauren Tan (pstack)" at `cursor/plugins/tree/main/pstack`, but `bootstrap.sh:102-106` and `catalog.md:28-29` install from `backnotprop/pstack`. A colleague who checks provenance (which the README's own rule at line 83 tells them to do) finds a mismatch. Pick the real upstream and use it everywhere.

**S3. The vendored MIT file has no license text** (VERIFIED)
- `hooks/lean-instruction.md:1` only says "(MIT, (c) 2026 benjamin-plus contributors)". MIT requires the permission notice to be included.
- Add `THIRD_PARTY_NOTICES.md` with the full JetBrains license text and the pinned SHA.
- README:89 "MIT licensed" is ambiguous next to third-party credits. Write "GroundWork itself is MIT (see LICENSE). Third-party skills keep their own licenses."

**S4. No version to pin or talk about** (VERIFIED: `git tag` is empty, 0 releases)
- "Re-run any time to update" (README:60), but the README never says to `git pull` first.
- Tag `v0.1.0`, add a short `CHANGELOG.md` (Keep a Changelog format), and document `git pull && ./bootstrap.sh` as the update path.

**S5. No CI** (VERIFIED: no `.github/`). `shellcheck -x` currently fails:
- SC2148 on `config.sh`: no shebang/directive. Add `# shellcheck shell=bash`.
- SC1091 on both `source=../config.sh` directives. Use `source=SCRIPTDIR/../config.sh`.
- SC2015 at `bootstrap.sh:112`.

Add `.github/workflows/ci.yml` with these jobs:
1. `shellcheck -x` on all scripts
2. SKILL.md frontmatter check: `name` equals the folder name, `description` is present and ≤1024 chars
3. `lycheeverse/lychee-action` on `*.md`, since README, catalog and research link to dozens of repos
4. a smoke test on `macos-latest`: `HOME=$(mktemp -d) ./bootstrap.sh --hook && ./bootstrap.sh --hook && ./uninstall.sh`, then assert `~/.claude` matches the starting state

**S6. No SECURITY.md** (VERIFIED absent)
This repo's whole point is installing standing instructions and a hook that runs with the user's permissions. Add a 10-line SECURITY.md covering:
- how to report a malicious or compromised catalog entry
- that core skills are fetched at install time, unpinned, from upstream `HEAD`
- how to audit what's installed: `ls -la ~/.claude/skills`

**S7. Undefined in-group jargon in the README** ("grill me", "slop", "shop", "buckets", "lean mode", "vertical slice")
A colleague reading cold for 30 seconds learns the *mechanism* but not the *outcome*. Add one "Who it's for / what you get" paragraph and a 5-line example transcript of `/kickoff`.

## NICE-TO-HAVE

- `CONTRIBUTING.md`: how to propose a catalog entry (hold it to `research/RUBRIC.md`, include flags, link the evidence) and how to add a personal skill. Move README:68-75 here.
- `.github/ISSUE_TEMPLATE/{bug.yml,catalog-suggestion.yml}` and `PULL_REQUEST_TEMPLATE.md` with a checklist: rubric met, SKILL.md read in full, catalog flags set.
- `.editorconfig`: LF, 2-space shell indent, final newline.
- Repo topics: `claude-code`, `agent-skills`, `claude-skills`, `developer-tools`, `project-scaffolding`.
- `bootstrap.sh --dry-run` that prints the change table without writing anything. This is cheap given B2's table, and it's the single biggest trust builder for cautious colleagues.
- Skill-name collisions: `shop`, `craft` and `kickoff` are generic, and `ln -sfn` (`bootstrap.sh:46`) silently replaces any existing *symlink* with the same name. Warn when an existing symlink points outside `$REPO`.
- FAQ/Troubleshooting covering:
  - `newproject: command not found` (PATH)
  - hook not firing (needs `--hook`, and a restart)
  - `npx skills` failures behind a corporate proxy
  - "can I use this alongside my team's repo CLAUDE.md?" (yes, project files outrank it; CLAUDE.global.md:6)

## Priority before sending to colleagues
1. B1 config/voice split
2. B2 uninstall, once-only backup and change table
3. B3 plus S1 install-section rewrite
4. S2 credits fix
5. S3 notices
6. S4 tag v0.1.0

CI, SECURITY.md and the rest can follow in the next week. Ship SECURITY.md first of those.

## Proposed README outline
1. **GroundWork**: one-sentence outcome plus who it's for ("Claude Code users who want every project to start from a written brief and a vetted, minimal skill set").
2. **What you get**: 4 bullets (kickoff interview, skill shopper, quality bar, curated catalog) and a short sample `/kickoff` exchange.
3. **Quick start**: prerequisites → clone → `./bootstrap.sh` → open Claude (CLI *or* VS Code) → type `/kickoff`.
4. **What setup changes on your machine**: table of file, purpose, flag and how to revert, plus "Keep the clone in place".
5. **Options**: the flags table, `--dry-run`, and lean mode (with its trade-off).
6. **Make it yours**: `config.local.sh` and `CLAUDE.local.md`, both git-ignored.
7. **Update / uninstall**: `git pull && ./bootstrap.sh`, and `./uninstall.sh`.
8. **Using it at work**: managed settings, network calls made only by `--core`, and project CLAUDE.md taking precedence.
9. **The catalog and how skills are vetted**: buckets table, link to RUBRIC and research.
10. **Troubleshooting / FAQ**.
11. **Contributing · Security · License and third-party notices · Credits**: credits that match the install sources.

## What's genuinely good
- The marker-block CLAUDE.md merge and the node-based settings.json merge are idempotent and keep the user's own content. Keep that design when you add uninstall.
- Base install makes no network calls; third-party pulls are opt-in (`--core`) and `--impeccable` is gated behind a read-the-flag warning.
- `newproject` validates names, never pushes, and creates repos as private by default.
