---
name: craft
description: Quality bar for writing and changing code. Match existing patterns, deep modules, honest names, no speculative abstraction, a slop checklist, and a polish pass that runs the project's proof commands before reporting done. Use when writing or changing code, and before saying a coding task is finished. Not for reviewing someone else's pull request.
---

# Craft

Write code a senior engineer would be glad to inherit: small, obvious, verified. Elegance means nothing is left to remove, not cleverness.

## Before writing

- **Say your assumptions.** If the request could mean two things, name both and ask, or state which one you're building and why. Don't pick silently. For trivial tasks, use judgment.
- **Read first.** Find how this codebase already does the thing: naming, layout, error handling, state, styling. Match it. Consistency beats preference.
- **Check current docs, not memory,** for framework and library APIs: read versions from the lockfile and the official docs for that version (Context7 if it's set up).
- **Know the proof.** Decide how you'll show it works (a test, a typecheck, a command, a screenshot) before writing the code.
- **Smallest real change.** Solve the problem in front of you, not requirements nobody stated.

## Design

- **Deep modules.** A small, clear interface hiding real work. If deleting a module just moves its code to the caller, it was a pass-through: inline it.
- **Rule of two.** Don't abstract (interface, factory, config option, generic, shared helper) until a second real use exists. Duplication once is fine; a third copy means extract.
- **Names tell the truth.** Name things for what they are in the domain (see `GLOSSARY.md` if the project has one). No `data`, `info`, `manager`, `helper`, `utils`, `handleStuff`. A good name makes a comment unnecessary.
- **Data flows one way.** Pass values in, return results out. Keep side effects at the edges.
- **Make wrong states impossible.** Types, enums and validation at the boundary, not defensive checks everywhere.
- **Handle errors where they can be handled.** Fail loudly at boundaries, with a message that says how to fix it. Never swallow errors.

## Slop to avoid

- Comments that restate the code, narrate the change ("// updated to use X"), or apologize. Comments explain *why*, only when it isn't obvious.
- Dead code, commented-out code, unused imports, leftover logging and debug flags *that your change created*. Pre-existing dead code you notice: mention it, don't delete it unasked.
- Drive-by edits: refactoring or "improving" code next to the change. Touch only what the task needs.
- Checks for cases that can't happen, try/catch that only re-throws, fallbacks that hide bugs.
- Wrappers that only rename another function.
- New dependencies for what the platform or existing dependencies already do.
- Placeholder content ("TODO: implement", lorem ipsum, fake data presented as real).
- Formatting or renaming churn unrelated to the task.
- Code far longer than the problem needs. If it could be half the length, rewrite it.
- For UI: templated AI aesthetics (identical cards, default gradients, everything centered). Use `impeccable` or `frontend-design`, whichever is installed, and the project's `DESIGN.md`.

## While building

- Work in vertical slices: thin end-to-end paths that run.
- Keep diffs reviewable. Past a few hundred lines, stop and split.
- When something breaks, find the root cause first (`systematic-debugging` if installed).
- Every bug fix gets a regression test that fails before the fix, passes with it, and fails again if the fix is reverted. Otherwise the test proves nothing.

## Polish pass (before saying "done")

1. Read your own diff (`git diff`). Cut what the task didn't need.
2. Check each name against what the thing does now.
3. Remove slop from the list above.
4. Run the `## Verification` commands from `CLAUDE.md`, cheapest first, and read the output (`verification-before-completion` if installed).
5. **Independent review** (below), for anything beyond a trivial edit.
6. Report what changed, how it was verified with the actual result, what the reviewer found and what you did about it, and anything left undone. Never claim success you didn't observe.

## Independent review

You wrote the code, so you're the worst judge of it: it's easy to explain a problem away. A separate reviewer that never saw your reasoning catches what you'd rationalize.

**When:** any feature, any bug fix, any change touching more than a couple of files, anything going to users, or whenever the user asks. Skip it only for trivial edits (a typo, a one-line config value).

**How:**
1. Know your base: the commit you started from (`git rev-parse HEAD` before your first edit; if you didn't note it, `git merge-base HEAD main`).
2. Start the reviewer subagent: `groundwork:reviewer` with the GroundWork plugin, `reviewer` otherwise. If neither exists, use a general-purpose subagent and tell it to review read-only, re-run the checks itself, and return a verdict with findings.
3. Give it **only**: the task in the user's words; paths to the brief, feature brief or acceptance checks; the base commit; the verification commands. **Don't** include your summary, your reasoning, or why you think it's fine. That's exactly what it must not inherit.

**Its findings:**
- Fix every **blocker** and **should-fix**. If you disagree with one, you may not dismiss it yourself: tell the user the finding word for word, then your reason, and let them decide.
- Fix nits when cheap; list the rest.
- After fixing, run one fresh review with the same inputs. If blockers remain after two rounds, stop and hand the open findings to the user.
- Never weaken a test, check or requirement to satisfy a finding.
