---
name: retrofit
description: Bring GroundWork into a project that's already underway, without the kickoff interview. Use when the user types /retrofit, or asks to "set this project up properly", "add skills to this project" or "what am I missing" in an existing codebase. Reads the code instead of grilling, fixes the project's CLAUDE.md, and shops for skills the project is missing.
---

# Retrofit

Kickoff is for blank folders. Retrofit is for the big project already in flight: learn it from the code, ask almost nothing, and leave it better set up than you found it.

## 1. Read the project, not the user

Gather everything in one pass before asking anything:

- `README`, `CLAUDE.md` / `AGENTS.md`, `PROJECT_BRIEF.md`, `DESIGN.md`, `docs/`.
- Package manifests and lockfiles (stack, versions, scripts), config files (tsconfig, tailwind, components.json, prisma, wrangler, supabase).
- Top-level structure, and the entry points it implies.
- `git log --oneline -40` and `git log --stat -10` for what's actively changing, and where the "fix" commits cluster.
- What already exists for proof: test runner and test count, typecheck, lint, CI config, e2e setup.
- Skills already present: `.claude/skills/` and `~/.claude/skills/`.

Then summarize back in 5 to 8 lines: what this is, the stack, what's in motion, what's solid, and where the gaps are (for example: "no tests on the pricing logic", "CLAUDE.md lists commands that no longer exist", "UI has no design system").

## 2. Ask at most two questions

Use the ask-question tool with options and a recommended answer:

1. "What's bugging you most right now?" Offer options drawn from the gaps you found.
2. Only if it changes the plan: "What's next on the roadmap?"

Skip both if the user already said.

## 3. Fix the agent's memory

- No `CLAUDE.md`? Write one from the kickoff template (`../kickoff/claude-project-template.md`), filled from what you read. Keep it under about 80 lines.
- `CLAUDE.md` exists? Run `claude-md-improver` if it's installed (report first, edits only after approval). Otherwise check every command and path in it against reality and propose fixes as a diff.
- Next.js project: prefer the version-matched docs Next generates (`next dev` on 16.3+, or `npx @next/codemod@canary agents-md`) over any Next skill. Ask before running the codemod.

Don't write `PROJECT_BRIEF.md` unless the user wants one. If they do, fill it from the code and the answers above, and mark guesses as guesses.

## 4. Shop

Run the `shop` skill. With no brief, use your summary and the user's answers as the shopping list, and weight the gaps you found most heavily. Shop's usual rules apply: catalog first, vetted, at most 8, installed only after approval.

## 5. Leave a proof loop

If the project can't prove it works with one command, propose the smallest fix: a test script, a typecheck script, or `/create-verification-skill` if pstack is installed (slash-only, so ask the user to type it). Don't build test suites nobody asked for. Propose, then wait.

## Finish

Report what changed (CLAUDE.md edits, skills installed) and the single most valuable next step for this project.
