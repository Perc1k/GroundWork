---
name: craft
description: The quality bar for writing code. Use whenever writing, changing or reviewing code, and always before saying a coding task is done. Covers design (deep modules, honest names, no speculative abstraction), slop to avoid, and a final polish pass with verification.
---

# Craft

Write code a senior engineer would be glad to inherit: small, obvious, verified. Elegance means there's nothing left to remove. It doesn't mean clever.

## Before writing

- **Read first.** Find how this codebase already does the thing: naming, file layout, error handling, state, styling. Match it. Consistency beats your preference.
- **Know the proof.** Decide how you'll show it works (a test, a typecheck, a command, a screenshot) before you write the code.
- **Smallest real change.** Solve the problem in front of you. Don't build for requirements nobody stated.

## Design

- **Deep modules.** A small, clear interface hiding real work. If deleting a module would just move its code to the caller, it was a pass-through. Inline it.
- **Abstractions are earned.** Add an interface, factory, config option or generic only when two real cases need it. One case is a guess.
- **Names tell the truth.** Name things for what they are in the domain (use the vocabulary in `PROJECT_BRIEF.md`). No `data`, `info`, `manager`, `helper`, `utils` or `handleStuff`. A good name makes a comment unnecessary.
- **Data flows one way.** Prefer passing values in and returning results out to reaching into shared state. Keep side effects at the edges.
- **Make wrong states impossible.** Use types, enums and validation at the boundary, not defensive checks sprinkled everywhere.
- **Errors are handled where they can be handled.** Fail loudly at boundaries with a message that says how to fix it. Never swallow errors silently.

## Slop to avoid

- Comments that restate the code, narrate the change ("// updated to use X"), or apologize. Comments explain *why*, only when the why isn't obvious.
- Dead code, commented-out code, unused imports, leftover `console.log` and debug flags.
- Defensive checks for cases that can't happen, try/catch that only re-throws, and fallbacks that hide bugs.
- Duplicated logic with small variations. Extract it once it's repeated three times, and not before.
- Wrapper functions that only rename another function.
- New dependencies for things the platform or existing deps already do.
- Placeholder content left in ("TODO: implement", lorem ipsum, fake data presented as real).
- Formatting or renaming churn unrelated to the task, which buries the real change in the diff.
- For UI: generic AI aesthetics (identical cards, default gradients, everything centered). Use the `frontend-design` skill if it's installed.

## While building

- Work in vertical slices: thin end-to-end paths that run, not layers built in isolation.
- Keep diffs reviewable. If a change grows past a few hundred lines, stop and split it.
- When something breaks, find the root cause before changing code. Use `systematic-debugging` if it's installed. Never stack guesses.

## Polish pass (before saying "done")

1. Re-read the full diff as a reviewer would. Cut anything the task didn't need.
2. Check every name against what the thing actually does now.
3. Remove slop from the list above.
4. Run the proving commands (tests, typecheck, lint, build) and read the output. Use `verification-before-completion` if it's installed.
5. Report what changed, how it was verified with the actual result, and anything left undone. Never claim success you didn't observe.
