---
name: retrofit
description: Sets up an existing, already-underway codebase for Claude Code without an interview. Reads the code, git history and any agent rule files, fixes or creates the project CLAUDE.md, finds gaps in tests and tooling, then hands off to the shop skill. Use when the user asks to set up, onboard or improve an existing repo for Claude. Not for empty folders (use kickoff) or for choosing skills alone (use shop).
---

# Retrofit

Kickoff is for blank folders. Retrofit is for the project already in flight: learn it from the code, ask almost nothing, and leave it better set up than you found it.

**The project's choices win.** Its stack, libraries, structure, conventions, tools and existing skills were picked by people who know things you don't. Never change, replace or remove any of them on your own judgment. Evaluate them only if the user asks, and then only recommend: they decide.

## 1. Read the project, not the user

Gather everything in one pass, narrowly:

- Agent guidance of every kind: `CLAUDE.md`, `.claude/CLAUDE.md`, `AGENTS.md`, `.cursor/rules/`, `.github/copilot-instructions.md`, `.windsurfrules`. Also `README`, `PROJECT_BRIEF.md`, `DESIGN.md`. For `docs/`, list it and open only the index.
- Manifests, lockfiles and config (tsconfig, tailwind, components.json, prisma, drizzle, wrangler, supabase).
- Top-level structure and the entry points it implies.
- `git log --oneline -40`, and `git log --stat -10 | head -80`, for what's changing and where fix commits cluster.
- Proof that exists today: test runner and test count, typecheck, lint, CI, end-to-end setup.
- Skills already available: your available-skills list, plus `.claude/skills/`.

Summarize in 5 to 8 lines: what this is, the stack, what's in motion, what's solid, and the gaps (for example "no tests on pricing logic", "CLAUDE.md lists commands that no longer exist").

## 2. Ask at most four questions

With the `AskUserQuestion` tool, each with options and a recommendation:

1. "How much should GroundWork do here?"
   - **Light setup** (recommended unless they asked for more): agent guidance and a proof loop. Nothing about the stack or existing skills is touched.
   - **Fill gaps**: light setup, plus skills for needs nothing in the project covers yet.
   - **Evaluate and recommend**: also review the stack, tooling and installed skills against the catalog and suggest options. Nothing changes until they pick.
2. "What's bugging you most right now?" Options drawn from the gaps you found.
3. "Is this repo shared with a team?" If yes: changes go to the team (commit `CLAUDE.md` and `.claude/skills/`) or stay personal (`CLAUDE.local.md` and personal skills, uncommitted)?
4. Only if it changes the plan: "What's next on the roadmap?"

Skip any the user already answered.

## 3. Fix the agent's memory

Follow `context-layer.md` (next to this file) for what goes where. Start by running `context-check.sh` (next to this file) and include its findings in what you propose. In the finish, suggest the user also run `/doctor prompt-audit` for a review of the writing (see "Keep it true" in `context-layer.md`).

- If the repo uses `AGENTS.md`, edit that and keep `CLAUDE.md` as a one-line `@AGENTS.md` import. Don't create a parallel file.
- No guidance file at all: write one from `claude-project-template.md` (next to this file), filled from what you read, keeping only what the code doesn't show. Only include lines about `PROJECT_BRIEF.md` or the `craft` skill if they exist for everyone who uses the repo.
- A guidance file exists: never rewrite it. Propose a diff that fixes what `context-check.sh` found and trims it toward the 100-line budget. If `claude-md-improver` is installed, use its report too. Put anything you add between GroundWork markers (`<!-- groundwork:<name>:start -->` / `end`) so later runs touch only those parts. Edit after approval.
- Offer the LSP plugin for the main language, and point to version-matched framework docs if the project has them.
- Next.js: follow the Next.js note in `catalog.md` (next to this file). Ask before running anything.
- **Speed setup**, from `speed-setup.md` (next to this file): propose pre-approved safe commands and a format-after-edit hook if the project lacks them. For big or multi-area repos, move area-specific guidance out of the root file into path-scoped `.claude/rules/` or folder `CLAUDE.md` files, so it loads only where it's needed. Write only after approval; on a shared repo, ask shared or personal.
- **Team setup** (shared repo, and only if the user wants teammates to have GroundWork too): offer to add the marketplace and plugin to `.claude/settings.json`, using the JSON under "For a team" in GroundWork's README (`extraKnownMarketplaces` for `Perc1k/GroundWork` plus `enabledPlugins` for `groundwork@perc1k`). Merge into existing settings; never drop keys. Tell them each teammate runs `claude plugin install groundwork@perc1k --scope project` once.

Don't write `PROJECT_BRIEF.md` unless the user wants one. If they do, fill it from the code and mark guesses as guesses.

## 4. Leave a proof loop

If the project can't prove it works with one command, propose the smallest fix: a test or typecheck script, or `/create-verification-skill` if installed (slash-only: ask the user to type it). Use the verification depths in `catalog.md` to size it. Propose, then wait.

## 5. Shop (only if they chose Fill gaps or Evaluate)

Light setup skips this step; mention once that `/shop` is there if they want it later.

Run the `shop` skill. With no brief, your summary and the user's answers are the shopping list; weight the gaps most heavily. Tell it which mode they chose:

- **Fill gaps:** shop only for needs nothing in the project covers. Their stack and installed skills are fixed; pick skills that fit them.
- **Evaluate and recommend:** for each place where something in the catalog might serve them better, show it as options with the tradeoffs: what they'd gain, what switching costs (rewrites, retraining, churn), and the risk. "Keep what you have" is always one of the options, first when switching would cost more than it gives. Recommend one, then wait. Change nothing they didn't pick.

## Finish

Report what changed (guidance file edits, skills installed, where), what you deliberately left alone, and the single most valuable next step.

**Workflow learning (offer once).** Run `../tuneup/learn.sh status` (relative to this file's folder). Only if it says plain `off` (not `on`, not `off (declined)`), ask one question with `AskUserQuestion`: "Want GroundWork to learn how you work and suggest setup changes over time? Metadata only, on this machine, deleted after 30 days; nothing you type is stored." Options: "Not now" and "Turn it on". On a work or managed machine, recommend "Not now". Then run `learn.sh optin` or `learn.sh decline`.
