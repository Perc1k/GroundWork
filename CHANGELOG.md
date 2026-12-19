# Changelog

All notable changes. Versions follow [semver](https://semver.org): a new major version means setup changes in a way you have to act on.

## Unreleased

### Added
- Issue templates ("Something broke", "Suggest a skill") and links to Discussions and private security reports. README points to Discussions for feedback.

## [0.8.0] - 2026-12-18

### Changed
- **`/checkup` is now `/tuneup`** (`/groundwork:tuneup` as a plugin). Claude Code's built-in `/doctor` uses `/checkup` as an alias, so with the clone-and-bootstrap install the two names clashed. Re-running `./bootstrap.sh` moves existing learner hooks to the new path; recorded data and decisions are kept. The weekly reminder now names the right command for each install type.

### Added
- Pointers to Claude Code's own checks, suggested and never started by GroundWork: `/doctor prompt-audit` for stale or contradictory instructions (retrofit, `/launch`, the context layer), and `/skill-doctor` for exact per-skill context costs (tuneup).
- `docs/testing.md`: the test protocol, every live run including failures, and what testing changed. README section "How we know it works".
- README: what the workflow learner does for you, with example suggestions.
- Offline checks: no skill may reuse a Claude Code built-in command name; the reminder names `/tuneup` for bootstrap installs; upgrades move old learner hooks; Claude Code's checks are pointed to, not run.

## [0.7.1] - 2026-12-18

### Added
- `scripts/live-test.sh`: runs GroundWork through real, signed-in Claude Code sessions in throwaway projects and prints a pass/fail report. Checks the reviewer catches a planted bug, a skipped test and an edited expectation without editing anything; that `craft` runs the review before "done"; that kickoff writes no code before approval; and that the learner records skill runs without storing message text. Allowed tools are listed explicitly (anything else is refused without asking), connectors are off, spending is capped (at most $10), and your projects, settings and session history are untouched.

## [0.7.0] - 2026-12-18

### Added
- **Independent reviewer** (`agents/reviewer.md`, `groundwork:reviewer` with the plugin): a read-only subagent that reviews a finished change against what was asked. It gets the task, the brief or acceptance checks, the base commit and the verification commands, never the implementer's reasoning. It re-runs the checks itself and looks for checks weakened to pass (edited expectations, skipped tests, `@ts-ignore`, `--no-verify`, swallowed errors), then returns a verdict with blocker, should-fix and nit findings.
- `craft`'s polish pass ends with that review for anything beyond a trivial edit. Every blocker and should-fix is fixed, or brought to the user word for word: the implementer can't dismiss a finding alone. At most two rounds, then open findings go to the user.
- Feature mode reviews before marking a feature shipped; `/launch` requires a clean review since the last release.
- Bootstrap links the reviewer into `~/.claude/agents/` (leaving an existing one alone); plugin mode leaves it to the plugin.

## [0.6.1] - 2026-12-18

### Added
- Kickoff runs a short domain pass for specialized domains (terms, relationships, rules that must always hold, edge cases into `GLOSSARY.md`): a lightweight ontology where grounding helps most.
- Catalog: ontology and knowledge-graph tooling for projects whose product is a knowledge graph (on the watchlist until vetted), and why memory-style "ontology" skills are skipped.

## [0.6.0] - 2026-12-18

### Added
- **Context layer** (`skills/kickoff/context-layer.md`, design in `docs/design/context-layer.md`): what goes in the always-loaded `CLAUDE.md` (only what the code doesn't show, under 100 lines), path-scoped rules, docs pointed to by path, and session progress. Kickoff, retrofit and feature mode follow it.
- **`context-check`**: reports stale paths, commands that no longer exist, and context over budget. Run by retrofit, at the end of feature mode and by `/launch`; also `scripts/context-check`.
- **Workflow learner v0** (opt-in, design in `docs/design/workflow-learner.md`): a background hook records metadata only, on your machine, deleted after 30 days. `/checkup` turns it on or off and suggests at most three setup changes, each with its evidence and strength; Try, Not now or Never. A one-line reminder at most weekly, quiet after two ignores. Offered once at the end of kickoff and retrofit.
- Research behind both: `research/11-context-native.md`, `12-context-external.md`, `13-workflow-learning.md`.

### Changed
- `CLAUDE.md` template: GroundWork-managed blocks (later runs only touch those), a Gotchas and a Docs section, "Compact instructions", and no folder-by-folder stack listing.
- Retrofit never rewrites an existing `CLAUDE.md`; it proposes a diff and offers the LSP plugin.
- Feature briefs gain Acceptance and Progress sections for work across sessions.
- Context7 moves from recommended to optional (mixed results, a prompt-injection history); version-matched local docs come first.
- `docs/MAP.md` is gone: repo overviews didn't help agents find files in paired tests.
- `--hook` also registers the learner's hooks (inactive until opt-in), except with `--plugin`, where the plugin provides them.

## [0.5.3] - 2026-12-18

### Changed
- New README hero and social preview, "Ask. Approve. Grab the stack.": a question bubble, an approved brief, and a claw lifting a stack of vetted skills. Light and dark versions, text outlined.

## [0.5.2] - 2026-12-18

### Changed
- Existing projects keep their choices. `/retrofit` now asks first how much to do: Light setup (guidance and a proof loop only, the default), Fill gaps, or Evaluate and recommend. Only the last suggests changing anything, as options with tradeoffs and "keep what you have" always offered.
- `/shop` shops around a project's existing stack and skills; `/shop refresh` asks before evaluating what's installed and never removes a skill without a yes for it.
- Feature mode builds with what the project already uses and asks before adding a new library.

## [0.5.1] - 2026-12-18

### Added
- Security audit of all 16 pinned skills and the `skills` installer (`research/10-security-audit.md`, summary in `SECURITY.md`): every file read at its pinned commit and checked against a real install; Impeccable's engine source reviewed for network use and its released binaries checked against their pinned checksums. Fifteen are safe; Impeccable is flagged "use with care".

### Fixed
- The drift check now watches every copy of a skill in its repo. It had been watching Impeccable's `.agent/` copy while the installer uses `.agents/`.
- GroundWork's installer calls pass `--no-telemetry`; `SECURITY.md` no longer claims `config set telemetry false` stops all of the installer's network use.

## [0.5.0] - 2026-12-18

### Changed
- `--diff-lock` and the weekly drift check now compare each pinned skill's own folder, not the whole repo. Unrelated upstream commits read as "unchanged" instead of opening an issue, a skill that moved is found by name, and the issue closes itself when nothing needs review. (The first run flagged two repos whose pinned skills hadn't changed.)
- `/launch` adds concrete secret checks (tracked `.env`, gitleaks or trufflehog, public env prefixes), a dependency vulnerability check, link previews and a 404 page for portfolio pieces, backups before migrations, and a flag for privacy and terms when collecting personal data or payments.
- Feature mode extends an overlapping feature brief instead of starting a rival, and marks the brief shipped when done.

### Added
- "For a team" in the README: the `.claude/settings.json` a repo needs so teammates get the marketplace and plugin, tested against Claude Code. `/retrofit` offers to add it on shared repos.

### Fixed
- Team installs: `--scope project` alone doesn't give teammates the marketplace; the README said it did.
- The one-step `--marketplace` install needs Claude Code 2.1.292, not 2.1.275.
- `SECURITY.md` named the wrong folder for `newproject`.

## [0.4.0] - 2026-12-18

### Added
- `/kickoff feature`: plans a big feature in an existing project with a short interview, a feature brief in `docs/features/` (template included), an approval gate, and a task plan.
- `/launch`: a release checklist matched to the quality bar (always: passing checks, no secrets, a rollback; then accessibility, error tracking, security review, load tests on staging and staged rollouts as the bar rises). Runs only safe checks itself and asks before each production step; records the launch in `docs/launches/`.
- Weekly GitHub Action (`pin-drift.yml`) that keeps one issue open listing pinned skills with upstream changes.
- README and `AGENTS.md`: installing for a whole repo (`--scope project`) or just yourself in one repo (`--scope local`).

## [0.3.1] - 2026-12-18

### Added
- A hero graphic for the README (light and dark), a 1280×640 link-preview image, and a plugin icon, all in one visual system: a construction section drawing with survey stakes for each stage. Text is outlined, so it renders the same everywhere. Sources in `assets/source/`.
- Plain-language label for the first build: "First working version, built and tested".
- The README opening now leads with the pitch, the install, why it's different, and the flow as steps.
- `AGENTS.md`: lets coding agents offer GroundWork as an option (plugin install from its marketplace, clone and bootstrap, or just borrowing the catalog), installing nothing without the user's go-ahead.

## [0.3.0] - 2026-12-18

### Added
- GroundWork is a Claude Code plugin and its own marketplace: `/plugin marketplace add Perc1k/GroundWork`, then `/plugin install groundwork@perc1k`. Plugin commands are namespaced (`/groundwork:kickoff`, `/groundwork:retrofit`, `/groundwork:shop`), so they can't override a team's own skills. Validated with `claude plugin validate`; about 420 always-on tokens.
- `./bootstrap.sh --plugin` for plugin users who also want the global rules, `newproject`, the pinned core, the hook or `--fast-explore`.
- CI runs `claude plugin validate`.

### Changed
- `newproject` moved from `bin/` to `scripts/` (a plugin's `bin/` goes on Claude's PATH and blocks claude.ai installs). The Explore agent moved to `extras/agents/` so the plugin never loads it; it stays opt-in through `--fast-explore`.
- The kickoff nudge names `/groundwork:kickoff` when the skills come from the plugin.

## [0.2.1] - 2026-12-18

### Changed
- `--fast-explore` is opt-in: `--all` no longer includes it, because Haiku search quality isn't measured here yet.
- Disclosure that the research and reviews were AI-assisted, in the README and `research/README.md`.

## [0.2.0] - 2026-12-18

### Added
- `--fast-explore`: an `Explore` subagent on Haiku that replaces Claude Code's built-in one, so codebase searches cost less and run faster. Removed by `--uninstall`.
- Speed setup (`skills/kickoff/speed-setup.md`), offered by kickoff and retrofit as files you approve: pre-approved safe commands, a format-after-edit hook (tested: formats only the edited file, never blocks), and path-scoped rules or folder `CLAUDE.md` files for big repos.
- Global rules: ask subagents for short summaries, and suggest `/clear` when switching to an unrelated task.
- README "Saving tokens" section.

## [0.1.0] - 2026-12-18

First release for sharing, after an independent review by six reviewers (`research/reviews/`).

### Added
- `/retrofit` for projects already underway, and `/shop refresh`.
- A six-bucket catalog backed by research reports, plus `research/0-core.md` for the global core and `research/7-gstack.md`.
- Verification organized by stage (pre-production, deploy, release, post-release, after Cindy Sridharan's taxonomy) with a ladder per quality bar that kickoff writes into a `## Verification` block in `CLAUDE.md`. New situational skills: Sentry's error-to-regression-test set, Grafana k6, Vercel CLI and flags, LaunchDarkly rollouts, Trail of Bits semgrep (`research/8-verification-stages.md`).
- `craft` requires regression tests that fail before a fix, pass with it, and fail again on revert.
- A final sweep of forums, awesome lists and registries (`research/9-final-sweep.md`) added Context7 and `source-driven-development` for current library docs, the Taste Skill for marketing pages, and Addy Osmani's spec workflow and GitHub Spec Kit as alternatives to kickoff.
- `craft`: state assumptions instead of choosing silently, surgical changes only (mention pre-existing dead code, don't delete it), and check current docs instead of memory. Kickoff: a short ideation pass for fuzzy ideas, a capability map for oversized ones, a "Deferred ideas" list, and tasks sized to about five files with acceptance checks.
- `skills.lock`: every core skill pinned to the commit that was reviewed. `./bootstrap.sh --diff-lock` shows upstream changes.
- `./bootstrap.sh --uninstall`.
- `config.local.sh` and `personal.md` (git-ignored) for personal settings, with `.example` templates.
- `newproject --code` to open the new project in VS Code.
- Optional lean mode (JetBrains' token-saving rules, vendored under MIT with its license).
- `tests/run.sh`, GitHub Actions CI on Linux and macOS (including stock bash 3.2), `SECURITY.md`, `CONTRIBUTING.md`.

### Fixed
- `CLAUDE.md` merge could delete content after a missing end marker, and missed blocks in files with Windows line endings. It now refuses unless the markers are well formed, and keeps the original as `*.pre-groundwork`.
- Kickoff ran `/shop` before `CLAUDE.md` existed, and wrote files before scaffolding, so generators refused the folder.
- The session hook broke on paths with spaces and left dead entries when the repo moved. It now runs through a stable, quoted path.
- The hook offered `/kickoff` in existing repos, the GroundWork repo itself, and non-project folders.
- `--core` hid installer warnings and reported success when installs failed.
- `newproject` left a half-made folder when GitHub repo creation failed.

### Changed
- The global `CLAUDE.md` block is now neutral. Personal details moved to `personal.md`.
- `reframe`, `sharpen` and `unslop` install from Lauren Tan's official `cursor/plugins`.
- Catalog corrections: missing dependencies (evals suite, `grilling`), the Figma rate limit, web-design-guidelines rule count, evidence wording, and flags for Impeccable and `iterate-pr`.
- The README is rewritten for colleagues: what setup changes, how to undo it, VS Code use, managed laptops.
