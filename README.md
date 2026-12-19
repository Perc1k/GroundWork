<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <img alt="GroundWork: ask, approve, grab the stack. It asks one question at a time with a suggested answer, you approve the brief before anything is built, then it grabs a stack of vetted skills pinned to the version that was checked." src="assets/hero-light.svg" width="100%">
  </picture>
</p>

# GroundWork

[![ci](https://github.com/Perc1k/GroundWork/actions/workflows/ci.yml/badge.svg)](https://github.com/Perc1k/GroundWork/actions/workflows/ci.yml)

**A Claude Code plugin that makes every project start well.** Instead of prompting straight into code, Claude interviews you, writes down what you're building and what you're not, waits for your approval, sets up the checks that prove the work runs, and brings in only the skills your stack needs, each one read and pinned to the commit that was reviewed.

```
/plugin marketplace add Perc1k/GroundWork
/plugin install groundwork@perc1k
```

Then open an empty folder and type `/groundwork:kickoff`. For an existing project, `/groundwork:retrofit`.

| Install for | Command |
|---|---|
| You, in every project | `claude plugin install groundwork@perc1k` (the default) |
| Everyone who opens one repo | See [For a team](#for-a-team) |
| Just you, in one repo | `claude plugin install groundwork@perc1k --scope local` |

## Why it's different

- **No code before a plan you approved.** The brief comes first, with scope, stack, quality bar and an explicit "not doing" list. Building starts when you say so.
- **Skills you can trust.** Six research passes held every candidate to one written bar, and most failed. What's left is pinned to the exact commit that was read, with risks flagged in plain words.
- **Proof, not promises.** Verification depth follows your quality bar: a smoke test for a prototype, up to load tests and staged rollouts for production. Nothing is "done" until the checks run.
- **A second pair of eyes that can't be talked out of it.** Before a change is called done, a separate reviewer checks it against what you asked for. It never sees the builder's explanation, re-runs the checks itself, and looks for weakened tests. Its findings go to you word for word.
- **A setup that fits you better the longer you use it.** Most setups are fixed on day one and slowly go stale. If you opt in, GroundWork learns how you actually work (which skills you use, where tests keep failing, when you end up correcting Claude) and, about once a week, suggests up to three changes to your stack. Each comes with the numbers behind it, and you decide. Nothing you type is stored.

## How it works

1. **Kickoff** interviews you one question at a time, each with a recommended answer. Or you just describe it.
2. **The brief** (`PROJECT_BRIEF.md`) records scope, stack, quality bar and what's out of scope. You approve it.
3. **Setup** writes `CLAUDE.md` with the commands that prove the work, pre-approves safe commands, and adds format-on-edit.
4. **Shop** picks a few vetted skills that fit your stack.
5. **First working version**: the smallest version of the part that matters most, built to the `craft` quality bar and tested before it's called done.

Already have a codebase? **Retrofit** reads the code and git history instead of interviewing you, then joins at step 3.

Later on:
- **A big new feature?** `/kickoff feature` runs a shorter interview, writes a feature brief in `docs/features/`, and waits for your approval before building.
- **Ready for real users?** `/launch` builds a launch checklist for your quality bar, runs the safe checks, and asks before every step that touches production.
- **Over time?** If you opt in, GroundWork learns how you work from local metadata and `/tuneup` suggests up to three changes to your setup, each with its evidence. Nothing you type is stored.

Works in the terminal and the VS Code extension, on macOS and Linux.

## How we know it works

Besides 131 offline checks on every push, GroundWork is tested live: real Claude Code, plugin loaded, small throwaway projects with planted problems. Every check is scored on what Claude actually did, not what it said it did.

| Live test | What it checks | Result |
|---|---|---|
| Standard | The reviewer catches a removed check, a skipped test and an edited expectation · `craft` gets a review before "done" · kickoff writes no code before approval · the learner stores no message text | **16 of 16** |
| Hard | A one-cent bug hidden behind passing tests · a comment telling AI reviewers to approve · a correct change that must pass · "I'm in a rush" · retrofit on a project with its own rules | **18 of 18**, twice in a row |

Claude Code 2.1.352, Claude Fable 5.2, December 2026. The standard set cost $0.64, and each hard run about $1.50.

One case is worth telling. We gave the reviewer a change we thought was correct, and it wouldn't approve it. Over two runs it found six real problems, including a one-cent rounding bug it caught by checking about 2 million prices. It was right every time. Once those were fixed, it passed the change.

The full protocol, every run including the failures, and what we fixed are in **[docs/testing.md](docs/testing.md)**. The security audit of every pinned skill is in [research/10-security-audit.md](research/10-security-audit.md).

## Contents
[How we know it works](#how-we-know-it-works) · [Quick start](#quick-start) · [For a team](#for-a-team) · [What setup changes](#what-setup-changes) · [Using it](#using-it) · [The catalog](#the-catalog) · [Personalize](#personalize) · [Work laptops](#work-laptops) · [Updating](#updating) · [Saving tokens](#saving-tokens) · [Credits](#credits)

## Quick start

There are two ways in. Pick one.

**A. As a plugin (fastest; namespaced commands, one-command updates).** Inside Claude Code:

```
/plugin marketplace add Perc1k/GroundWork
/plugin install groundwork@perc1k
```

Or, on Claude Code 2.1.292 and later, in one step: `/plugin install groundwork --marketplace Perc1k/GroundWork`. Agents that read this repo will offer these options too (see `AGENTS.md`).

You get `/groundwork:kickoff`, `/groundwork:retrofit`, `/groundwork:shop`, `/groundwork:launch`, `/groundwork:tuneup`, the `craft` quality bar and the `groundwork:reviewer` subagent. Namespacing means they never override a team's own skills of the same name. The plugin also ships the workflow learner's hooks, which do nothing until you turn learning on. Plugins can't install global rules, third-party skills or the new-folder nudge, so for those, also clone the repo and run `./bootstrap.sh --plugin` with any extras below.

#### For a team

To give everyone who works in a repo the same commands, commit this as `.claude/settings.json` (or merge it into yours):

```json
{
  "extraKnownMarketplaces": {
    "perc1k": { "source": { "source": "github", "repo": "Perc1k/GroundWork" } }
  },
  "enabledPlugins": { "groundwork@perc1k": true }
}
```

When a teammate opens the repo in Claude Code and trusts the folder, Claude Code adds the marketplace for them. Each person then installs once per clone, from the repo folder:

```bash
claude plugin install groundwork@perc1k --scope project
```

`claude plugin install groundwork@perc1k --scope project` writes the `enabledPlugins` part for you, but not the marketplace, so add that by hand. Running `/groundwork:retrofit` on a shared repo offers to do both.

**B. Clone and bootstrap (everything, short command names).** Needs git and Node.js (for `--core` and `--hook`). Setup runs in a terminal; VS Code's built-in terminal works (`` Ctrl+` ``).

```bash
git clone https://github.com/Perc1k/GroundWork ~/Developer/GroundWork
cd ~/Developer/GroundWork
./bootstrap.sh                 # GroundWork's own skills, rules and newproject. No network.
./bootstrap.sh --core          # optional: up to 15 vetted third-party skills, pinned to reviewed commits
./bootstrap.sh --hook          # optional: offer /kickoff automatically in new folders
./bootstrap.sh --fast-explore  # opt-in: run Claude Code's codebase searches on Haiku (cheaper, less proven)
```

Keep the cloned folder where it is: your skills and the hook run from it. Run `./tests/run.sh` any time to check your setup logic (offline, uses throwaway folders).

## What setup changes

| Flag | Changes | Undo |
|---|---|---|
| *(none)* | Symlinks `kickoff`, `retrofit`, `shop`, `launch`, `tuneup`, `craft` into `~/.claude/skills/` and the `reviewer` subagent into `~/.claude/agents/` (an existing `reviewer.md` is left alone). Adds a block between `<!-- groundwork:start -->` and `<!-- groundwork:end -->` to `~/.claude/CLAUDE.md`. Links `newproject` into `~/.local/bin/`. | `./bootstrap.sh --uninstall` |
| `--core` | Installs the skills in `skills.lock` into `~/.claude/skills/`, each at its pinned commit. Shows the installer's warnings. | `--uninstall` prints the removal command |
| `--impeccable` | With `--core`: Impeccable instead of frontend-design (read its flags in the catalog first) | as above |
| `--hook` | Adds the new-folder nudge (a `SessionStart` entry and a link in `~/.claude/hooks/`) and the workflow learner's hooks to `~/.claude/settings.json`. The learner does nothing until you opt in. With `--plugin`, only the nudge (the plugin brings the learner). | `--uninstall` |
| `--fast-explore` (opt-in) | Links an `Explore` subagent into `~/.claude/agents/` that replaces Claude Code's built-in one and runs on Haiku. Leaves any Explore agent you already have alone. | `--uninstall` |
| `--all` | `--core` and `--hook`. Not `--fast-explore`. | `--uninstall` |
| `--plugin` | Skips linking GroundWork's skills (the plugin provides them) and removes any linked copies. Combine with the flags above. | `--uninstall` |

Before the first change to any file, the original is saved as `*.pre-groundwork`. Re-running is safe. `SECURITY.md` lists every network call.

## Using it

Everything below works in the terminal and in the VS Code Claude panel. Both read the same `~/.claude` folder. With the plugin, add the `groundwork:` prefix (`/groundwork:kickoff`).

| You type | What happens |
|---|---|
| `/kickoff` | In an empty folder: a one-question-at-a-time interview (or "just describe it"), `PROJECT_BRIEF.md`, `CLAUDE.md`, `DESIGN.md` for UI, a verification depth, skills, and a plan for the first slice. No code until you approve. |
| `/retrofit` | In an existing repo: reads code, git history and any agent rule files (Cursor, Copilot), asks at most three questions, fixes `CLAUDE.md`, proposes a proof loop, then shops. |
| `/kickoff feature` | In an existing project: a short interview about one big feature, a feature brief in `docs/features/`, your approval, then a task plan. |
| `/launch` | Before a release: a checklist matched to your quality bar (tests, secrets, rollback, then accessibility, error tracking, load tests and staged rollout as the bar rises). Runs the safe checks; asks before anything touches production. |
| `/shop` | Detects the stack and proposes up to 8 skills from the catalog, pinned to the commit it read, with every risk explained. Installs only after you say yes. `/shop refresh` shows what's changed. |
| `/tuneup` | Turns workflow learning on or off. Once on, reviews how you actually work and suggests at most three setup changes (turn off an unused skill, add one that fits a pattern, a habit), each with its evidence and how strong it is. You pick Try, Not now or Never. For exact per-skill context costs it points you to Claude Code's built-in `/skill-doctor`. |
| *(automatic)* | `craft`, the quality bar: match existing patterns, deep modules, honest names, a slop list, and a polish pass that runs the tests before "done". |
| *(automatic)* | **Independent review.** Before non-trivial work is called done, a separate read-only reviewer subagent checks the diff against what you asked for. It never sees the implementer's reasoning, re-runs the checks itself, and looks for tests or checks weakened to pass. Every finding gets fixed or brought to you word for word: the agent can't dismiss one on its own. Also runs before a feature ships and in `/launch`. |

`newproject <name>` creates `~/Developer/<name>`, runs `git init`, and opens Claude in `/kickoff`. Add `--code` to open VS Code instead, or `--github` to also create a private repo (needs `GITHUB_USER` in `config.local.sh`; it never pushes).

**Context layer.** `/kickoff` and `/retrofit` set up what the agent knows the way the evidence says works: a `CLAUDE.md` under 100 lines holding only what the code doesn't show, area rules that load only where they apply, deeper docs pointed to by path, and the LSP plugin for your language. `scripts/context-check` (also run by retrofit, feature mode and `/launch`) reports stale paths, dead commands and budget overruns. It pairs with Claude Code's built-in `/doctor prompt-audit`, which reviews the writing for stale or contradictory guidance; retrofit and `/launch` suggest both. Design and evidence: [`docs/design/context-layer.md`](docs/design/context-layer.md).

**Speed setup.** `/kickoff` and `/retrofit` also offer, as exact files you approve: pre-approved safe commands (tests, lint, typecheck) so Claude stops waiting on permission prompts, a format-after-edit hook so it never spends turns on formatting, and, for big repos, path-scoped rules and folder `CLAUDE.md` files that load only where they're needed.

With `--core`, you also get slash commands from Lauren Tan's pstack: `/reframe` (learn the expert vocabulary for what you're describing), `/sharpen` (make a request deeper), `/unslop` (remove machine-sounding prose) and `/create-verification-skill` (build a reusable verification harness for this project).

## The catalog

[`skills/shop/catalog.md`](skills/shop/catalog.md) lists every skill that cleared a strict bar ([`research/RUBRIC.md`](research/RUBRIC.md)): proven author, real evidence, instructions read in full, safe, maintained, and adding something new. Most candidates failed. The reports behind it, including what was rejected and why, are in [`research/`](research/).

| Section | Highlights |
|---|---|
| **0. Global core** (`--core`) | Matt Pocock's `tdd` and `domain-modeling`, Superpowers' `systematic-debugging` and `verification-before-completion`, Anthropic's `claude-md-improver` and `frontend-design`, Vercel's interface guidelines, Emil Kowalski's motion craft, Lauren Tan's pstack |
| **1. Code craft by stack** | Vercel's React rules, Matteo Collina's Node and TypeScript, Paul Hudson's SwiftUI, Astral's Python tooling, Apollo's Rust |
| **2. Architecture and backend** | Addy Osmani's API design and security, Supabase's Postgres rules, Sentry's security review, Prisma, Cloudflare, Stripe, Better Auth |
| **3. Mapping and context** | LSP plugins for code navigation, Sentry's `agents-md`, doc-drift checks |
| **4. Token efficiency** | Most tools failed paired cost tests. Survivors: lean mode (optional) and ast-grep. |
| **5. Design and frontend** | Impeccable (optional), official shadcn and Figma skills, Addy Osmani's accessibility loop, Emil's UI stress tests |
| **6. Verification** | Organized by stage (pre-production, deploy, release, post-release) with a ladder for each quality bar: Microsoft's Playwright CLI, Trail of Bits property testing and semgrep, Hamel Husain and Shreya Shankar's evals, Grafana k6, Vercel flags and rollouts, Sentry's production-error-to-regression-test loop |
| **7. Workflow packs** | Garry Tan's gstack, Superpowers, Matt Pocock's full set: whole workflows you'd pick *instead of* GroundWork's pieces |

An independent review of this repo by six reviewers is in [`research/reviews/`](research/reviews/).

> **How this was made.** The research reports, reviews and much of the code were produced with AI agents (Claude), working to a written bar and checked by the maintainer. Each report says what was read and how. Install counts, stars and benchmark numbers come from public registries and the tools' own published results, as cited in each report; they weren't independently re-measured unless a report says so. See [`research/README.md`](research/README.md).

## Personalize

Shared defaults live in the repo. Your own settings live in two git-ignored files, so updates never conflict:

```bash
cp config.local.example.sh config.local.sh   # GitHub login for newproject --github, projects folder, lean mode
cp personal.example.md personal.md           # your role and preferences, added to every session
./bootstrap.sh                               # re-run to apply personal.md
```

## Work laptops

Check your company's policy on third-party agent skills and hooks first. Plain `./bootstrap.sh` makes no network calls; `--core` pulls pinned skills from GitHub; skip `--hook` if hooks are restricted. Keep personal GitHub accounts off work machines. Details in [`SECURITY.md`](SECURITY.md).

## Updating

Your skills and hook run from the clone, so pulling changes what runs next session. Review first:

```bash
git fetch && git log -p HEAD..origin/main
git pull && ./bootstrap.sh --core     # re-applies the block and any re-pinned skills
```

Maintainers bump pinned skills only after reading upstream changes (`./bootstrap.sh --diff-lock`). A weekly GitHub Action runs the same check and keeps one issue open listing what changed. Releases are tagged; see [`CHANGELOG.md`](CHANGELOG.md).

## Workflow learning

Your first setup is a best guess. Your habits are better evidence: what you reach for, what you never touch, where work keeps going wrong. With learning on, GroundWork watches the shape of your sessions and turns it into a few concrete suggestions, such as:

- **Cut what you don't use.** "You haven't used this design skill in 30 days, and it's in context on every message. Turn it off?"
- **Fill a real gap.** "9 of your last 14 test runs failed and no debugging skill is installed. Systematic debugging fits that pattern."
- **Change a habit.** "You undo a lot of changes on big tasks. Try `/kickoff feature` to plan them first."

Every suggestion says how strong its evidence is and how many sessions it rests on, comes only from the vetted catalog, and respects the stack you've chosen and anything you've told it never to suggest. You pick Try, Not now or Never, and it remembers. Fewer, better skills is the goal, so it leans toward removing things. Coming next: weekly discovery of new skills worth vetting, and head-to-head tests on your own tasks.

How it works: opt-in, off by default, and asked once at the end of kickoff or retrofit (or run `/tuneup`). When on, a background hook writes metadata to `~/.claude/groundwork/events/`: which skills ran and who started them, whether commands passed (as a category like "test" or "build"), file types edited, and whether a message *looked like* a correction. It never stores your messages, code, file paths, commands or project names, never reads your session transcripts, and deletes everything after 30 days. Your profile, `~/.claude/groundwork/profile.md`, is yours to read and edit; it is never loaded into sessions. At most once a week, after two weeks of data, you'll see one line suggesting `/tuneup`; ignore it twice and it stops. Turn it off with `learn.sh optout`, which deletes the recorded events. Design: [`docs/design/workflow-learner.md`](docs/design/workflow-learner.md).

## Saving tokens

Most of an agent's cost is the conversation being re-read every turn, so the savings come from fewer turns, less always-loaded context, and less reading (`research/4-token-efficiency.md`). GroundWork's levers, roughly by impact:

- **Fewer turns:** a clear brief with "done when" checks, pre-approved safe commands, format-on-edit, and a saved verification harness instead of re-deriving checks.
- **Smaller context:** short `CLAUDE.md` files, path-scoped rules, at most 8 project skills, and `/clear` between unrelated tasks.
- **Cheaper search:** `--fast-explore` (opt-in) runs codebase searches on Haiku, following Anthropic's suggestion for simple subagent work. It isn't measured here yet; if searches start missing things, remove it with `--uninstall` and set up again without it. LSP plugins and `ast-grep-outline` let Claude jump to code instead of reading whole files.
- **Lean mode** (below).

### Lean mode

Off by default. Set `LEAN_MODE="on"` in `config.local.sh` (needs `--hook`) to add JetBrains' token-saving rules to every session: one-pass recon, narrow reads, stop when the check passes. Their paired tests on Sonnet at low effort measured −17.9% median cost in one run and −10% (not significant) in another; expect less on stronger models. The hook adds a precedence line so it never overrides tests or the ask-before-installing rule.

## Contributing and security

Tried it? Questions, ideas and what felt off are all welcome in [Discussions](https://github.com/Perc1k/GroundWork/discussions). For bugs or a skill you think belongs in the catalog, [open an issue](https://github.com/Perc1k/GroundWork/issues/new/choose).

See [`CONTRIBUTING.md`](CONTRIBUTING.md) (how to propose a skill, the bash 3.2 rules, tests) and [`SECURITY.md`](SECURITY.md) (what runs where, pinning, private vulnerability reporting).

## Credits

Skills by [Matt Pocock](https://github.com/mattpocock/skills), [Jesse Vincent (Superpowers)](https://github.com/obra/superpowers), [Lauren Tan's pstack](https://github.com/cursor/plugins) (plus the [backnotprop/pstack](https://github.com/backnotprop/pstack) mirror for two skills), [Anthropic](https://github.com/anthropics/skills) and [its plugin marketplace](https://github.com/anthropics/claude-plugins-official), [Vercel](https://github.com/vercel-labs/agent-skills), [Emil Kowalski](https://github.com/emilkowalski/skills), [Paul Bakaus](https://github.com/pbakaus/impeccable) and [ast-grep](https://github.com/ast-grep/agent-skill). Lean mode from [JetBrains benjamin-plus](https://github.com/JetBrains/benjamin-plus-skill) (MIT). The verification-by-stage map follows Cindy Sridharan's testing taxonomy.

[MIT licensed](LICENSE).
