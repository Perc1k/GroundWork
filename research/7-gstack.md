# gstack (garrytan/gstack) evaluation

**Recommendation: (a) add as an opt-in "workflow pack" entry with flags. Not in `bootstrap.sh`, never cherry-picked, never mixed with GroundWork's own interview/review/browser/PR skills in one project.**

Checked: shallow clone at `a7273c0` (2026-12-18, v1.113.0.0). Read the setup, update-check, telemetry and skill-start scripts plus the core SKILL.md files. Ran `./setup --no-browser` in a fake HOME (rc 0).

## Inventory (67 top-level skills in 8 packs)

The default **Core-10** is installed by `./setup`. Everything else is opt-in with `--pack`. Evidence labels are gstack's own.

| Skill | What it does | Quality / evidence |
|---|---|---|
| /office-hours | YC-style interview with a hard no-code gate: premise challenge, 2-3 alternatives, design doc | Sharp. *untested* |
| /autoplan | CEO → design → DX → eng plan reviews | *untested* |
| /plan-ceo-review | Scope expansion or reduction | *no difference* |
| /plan-eng-review | Architecture, data flow, edge cases, tests | *untested* |
| /review | Diff review with evidence-backed `path:line` findings, fix-first, optional Codex second model, `--army` specialists | Best in pack. *helps* |
| /qa, /qa-only | Reproduce, fix, regression test, re-verify (browser/API/CLI) | Strong method. Needs gstack's browser. *untested* |
| /gstack-ship (was /ship) | Tests and review panel, **bumps VERSION + CHANGELOG, pushes, opens a PR** | *untested* end to end |
| /careful, /freeze, /unfreeze, /guard | PreToolUse destructive guard and a directory edit lock | Guard measured |
| Design, browser, release, ops, dev-tools, iOS, gbrain packs | design-review (1,060 lines, commits on its own), browse, scrape, setup-browser-cookies, pair-agent (ngrok), canary, retro, codex, etc. | Almost all *untested* |

**/investigate and /cso no longer exist.** gstack deleted both after its own evals found no gain over a plain prompt.

## What `./setup` does (verified)

- Runs `bun install` and compiles Bun binaries (`browse`, `design`, `pdf`, others). Downloads Chromium unless `--no-browser`. It installs Bun only with `--yes` or a prompt (pinned and checksummed), and never edits PATH or shell profiles.
- Symlinks Core-10 into **global** `~/.claude/skills/`. There is no project scope.
- **Writes two hooks into global `~/.claude/settings.json` by default:** a PreToolUse destructive guard on Bash|PowerShell and a Stop timeline hook. It prompts for three plan-tune hooks. `--team` adds a SessionStart **silent auto-update** hook.
- Creates `~/.gstack/` (config, notes, an `owner.md` personal-details template, and design docs under `~/.gstack/projects/`, which sit outside the repo).
- Leaves no background process. The browse daemon starts on first use.
- Every skill runs `~/.claude/skills/gstack/bin/gstack-skill-load` first and calls about 36 of the 237 `gstack-*` binaries.

## Update check and telemetry

- **Update check:** runs at each *skill start* (not each session), cached about an hourly TTL. It calls `git ls-remote`, raw.githubusercontent.com and the GitHub API. It only prompts to upgrade (`auto_upgrade` defaults to false, channel `stable`). Disable it with `gstack-config set update_check false` (verified). Pin it by avoiding `--team` and `auto_upgrade`. An upgrade re-runs setup, which can change hooks.
- **Telemetry:** **off by default** with a one-time consent prompt. If you opt in, it sends skill, outcome, duration, OS, model family and a device ID to gstack's Supabase, plus an update-check ping. It never sends code or paths. Even when off, `/careful` writes the repo name to a local `~/.gstack/analytics/skill-usage.jsonl`. Codex second-model review sends code to OpenAI if the Codex CLI is logged in (`gstack-config set codex_reviews disabled`).

## /setup-browser-cookies

It decrypts cookies from a real Chromium-family profile using the **macOS Keychain "Safe Storage" key** (libsecret on Linux, DPAPI on Windows) and loads them into gstack's local headless Chromium. Nothing is uploaded. It asks for the browser, profile and domains first, and importing every cookie needs explicit consent. It's still credential access. On macOS, /browse prefers the third-party **Aside** browser with your real sessions.

## The CLAUDE.md instruction

Browser-pack users are told to add *"Use /browse from gstack for all web browsing. Never use mcp__claude-in-chrome__* tools."* It disables Claude in Chrome and fights GroundWork's one-driver rule. **Don't add it.** If gstack is the browser driver, name /browse as the single driver locally instead of `playwright-cli`.

## Overlaps (all direct)

- **kickoff vs /office-hours:** both interview before code, and office-hours stores its doc outside the repo.
- **code-review + craft vs /review:** /review is better *measured*, but it auto-fixes code and needs gstack binaries.
- **playwright-cli vs /browse + /qa:** two browser drivers.
- **impeccable / web-design-guidelines vs /design-review:** design-review is untested and commits on its own.
- **iterate-pr vs /gstack-ship:** both push on their own. Ship also imposes VERSION/CHANGELOG.
- **The global guard hook** fires in *every* project, gstack or not.

## Evidence (not marketing)

- **Adoption:** 143.4k stars and 21.2k forks (GitHub page). On skills.sh the router has 25.8K installs, but individual skills have about 400-800 each (review 585, office-hours 755). Fame inflates the stars.
- **Public preregistered evals** (gstack-evals), rare and candid:
  - The ship review panel caught 78.9% vs 42.2% of planted bugs (Opus 5.5) at 2.4× the cost. It didn't beat two plain reads plus a second model.
  - `/review --army` found blockers on 10/30 vs 0/30 held-out PRs, at 0.63 false blockers per PR. The current lean default is **not re-measured**.
  - The guard caught 98.1% of destructive commands with 0.39% false asks, but on mostly sysadmin benchmark commands.
- **Against it, from its own data:** Core-10 installed but idle scored 82/120 vs 83/120 plain. Plain GPT-6.3 matched the full ship workflow on 12/12 tasks at **7.4-11× lower cost**. The bugs are home-field (from gstack's own PRs).
- **Press:** TechCrunch (Mar 2026) reported the "it's just prompts" and fame criticism. No independent engineering review found.
- **Churn:** v1.113, a 3.4 MB CHANGELOG, renamed and deleted skills.

## Why not (b) cherry-pick

**It doesn't work (tested).** `npx -y skills add garrytan/gstack -l` finds only 1 skill, the `gstack` router, because the root SKILL.md stops the scan. `--full-depth -s review -s office-hours -p` installs, but each file still references `~/.claude/skills/gstack/...` 14-16 times and needs 36 missing binaries. The skills run in "degraded mode" and can't load their own `sections/`.

## Why not (c) reject

The credible author, unusually transparent evals and two measured wins (/review and the guard) justify a *pack* entry, like Superpowers, which also adds a hook. It fails the bar as individual catalog skills.

## Catalog text (section 7)

```markdown
| gstack (Core-10) | garrytan/gstack | You want Garry Tan's full sprint (office-hours → autoplan → review → qa → gstack-ship) *instead of* kickoff/code-review/playwright-cli/iterate-pr | **Global only; can't be cherry-picked.** Adds a global PreToolUse destructive guard + Stop hook to ~/.claude/settings.json for every project. Update check on skill start. Telemetry off by default; Codex review sends code to OpenAI if Codex is logged in. /gstack-ship bumps VERSION/CHANGELOG, pushes, opens PRs. Only /review and the guard show measured gains; installed-but-idle showed none. |
```

Install (verified in a fake HOME; needs Bun ≥1.3.3):

```bash
git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack \
  && cd ~/.claude/skills/gstack && ./setup --no-team --no-plan-tune-hooks --no-browser \
  && bin/gstack-config set telemetry off && bin/gstack-config set update_check false
```

For browser QA later, rerun `./setup --add-include qa-only` without `--no-browser`. Skip `--team` and `--pack browser`. Uninstall with `~/.claude/skills/gstack/bin/gstack-uninstall`.

Add to **Pick one per job:** "Interview: `kickoff` or `/office-hours`. Review: `code-review` or gstack `/review`. Browser: `playwright-cli` or `/browse`. PR: `iterate-pr` or `/gstack-ship`."
