# Design: the context layer

**Status:** built, 2026-12-18 (v0.6.0) · **Evidence:** `research/11-context-native.md`, `research/12-context-external.md`

## The idea in one paragraph

Claude Code already has four context tiers built in. GroundWork shouldn't invent a fifth system; it should fill each tier with the right things, keep each one small, and keep it true. The evidence is consistent: a small always-loaded layer of facts the agent can't work out from the code, plus an index that points to everything else, beats long overviews and beats hoping the agent goes looking. Generated context that nobody trimmed makes agents slightly worse and noticeably more expensive.

## The tiers

| Tier | Loads | What goes in it | Budget | Kept true by |
|---|---|---|---|---|
| **0. Always** | Every turn, and again after compaction | `CLAUDE.md`: commands, verification steps, conventions the interview surfaced that the code doesn't show, gotchas, and pointers (brief, design, glossary) by path. A short "Compact instructions" section. A compact docs index when the framework ships version-matched docs. | ≤100 lines, about 2k tokens. Anthropic's ceiling is 200. | `context-check` (below), retrofit, feature finish |
| **1. By area** | When Claude first touches matching files | `.claude/rules/*.md` with `paths:` for stack or folder conventions; subfolder `CLAUDE.md` in big repos | Each rule under ~150 lines | Same |
| **2. On demand** | When read or invoked | Skills; `PROJECT_BRIEF.md`, `DESIGN.md`, `GLOSSARY.md`, decision records, feature briefs; code via LSP and search | Few model-invoked skills: every description costs tokens each turn | `/shop refresh`, the workflow learner |
| **3. Session** | Per session, re-injected after compaction | For multi-session work: the feature brief's progress section and acceptance list. A one-line state pointer from a `SessionStart` hook on `compact` | Pointer under 500 characters | Feature mode updates it as tasks finish |
| **4. Learned** | Only when the user runs a review | The workflow learner's profile (see `workflow-learner.md`) | Never auto-loaded | The learner, with user-approved edits |

## Rules

1. **Write from the interview, then cut.** Never ship a raw generated overview. Every always-loaded line must be something the agent couldn't learn by reading the repo. (ETH Zurich: unedited generated files cost 20–23% more and didn't help.)
2. **Point, don't import.** Reference the brief and other docs by path in backticks. `@import` costs the same as pasting the file in.
3. **An index beats a skill for reference knowledge.** When the framework ships version-matched docs (Next.js does), add a compact index of them to the always-loaded file instead of a docs skill. (Vercel: 100% vs 53%.)
4. **No architecture tours.** Repo overviews didn't help agents find the right files. For "where does X live", use LSP plus search. This drops `docs/MAP.md` from GroundWork entirely.
5. **Managed blocks.** GroundWork writes its parts of `CLAUDE.md` between `<!-- groundwork:… -->` markers (HTML comments cost nothing) and only ever regenerates those. Everything else in the file is the user's.
6. **Never overwrite** an existing `CLAUDE.md` or `AGENTS.md`. Propose a diff. With `AGENTS.md`, keep `CLAUDE.md` as `@AGENTS.md` plus Claude-only lines.
7. **Hooks for hard rules.** Anything that must never happen (reading `.env`, force-pushing) goes in settings or a hook, not in emphatic prose.
8. **Hooks to avoid:** per-prompt injection (pays tokens on every message) and re-printing `CLAUDE.md` from a hook (loads it twice).

## Keeping it true: `context-check`

A small script, no model, run by retrofit, at the end of feature mode, by `/launch`, and optionally in CI:

- Every path the always-loaded files mention exists.
- Every command they list is a real script, binary or Make target.
- Line and token counts per tier, against the budgets above.
- Skills: description length, and model-invoked count.

It reports; it doesn't edit. Fixes go through the same approve-a-diff flow as everything else. (Drift is common: 23% of 356 repos had stale references.)

## Navigation and docs

- **Offer the official LSP plugin** for the project's language during setup (TypeScript, Python, Go, Rust). It's cheap and official; there's no benchmark yet.
- **Context7 becomes optional, not recommended.** Measured results are mixed, it had a prompt-injection vulnerability, and our researcher found one of its pages carrying instructions aimed at AI agents.

## What changes in GroundWork

- A shared `context-layer.md` reference that kickoff, retrofit and feature mode follow.
- The `CLAUDE.md` template: managed-block markers, "Compact instructions", the brief by path, a docs-index slot, and a 100-line budget.
- Setup step: LSP offer, docs index when available, path-scoped rules when a repo is big enough to need them.
- Feature briefs gain a progress section and an acceptance list that only flips from failing to passing.
- `scripts/context-check`, with tests.
- `docs/MAP.md` references removed; the catalog's Context7 entry downgraded.
- Optional `SessionStart` (`compact`) hook that prints a one-line state pointer.
