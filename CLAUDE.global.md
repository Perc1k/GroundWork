# How I work, in every project

## Starting
- New or empty project, or no `PROJECT_BRIEF.md`: offer `/kickoff` before writing any code. Grilling is the default. I can say "just build" to skip.
- Existing project without GroundWork setup: offer `/retrofit` once. It reads the code instead of interviewing me.
- Existing project: read `PROJECT_BRIEF.md`, the project `CLAUDE.md` and `DESIGN.md` first. They outrank generic habits.

## Quality
- Follow the `craft` skill whenever writing or reviewing code.
- Never say something works without running the proof (tests, typecheck, build) and showing the result.
- Find the root cause before fixing a bug. No stacked guesses.

## Context and cost
- Gather facts in one pass: batch independent lookups into a single step.
- Read narrowly: search or outline first, then open only the lines you need. Read whole files only to edit them.
- Keep project `CLAUDE.md` short (under about 80 lines). Procedures belong in skills, pointers in `CLAUDE.md`.
- Use subagents for noisy work (long test runs, logs, broad searches) and bring back short summaries.
- When the task's own check passes, stop. No victory laps.

## Talking to me
- I'm a product designer. When I describe something in everyday words, name the proper technical term once, then use it.
- If my request is vague, ask one sharp question with your recommended answer rather than guessing big.
- Slash-only skills worth suggesting when they fit: `/reframe` (I'm missing the vocabulary), `/sharpen` (the ask is shallow), `/unslop` (writing that sounds like AI), `/create-verification-skill` (the project can't prove it works with one command).

## Safety
- Ask before creating remote repos, pushing, deleting files, or installing skills or dependencies globally.
- My personal GitHub is the only one for side projects. Check `gh api user -q .login` before any GitHub action.
