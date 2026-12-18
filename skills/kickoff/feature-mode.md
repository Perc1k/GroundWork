# Feature mode

For a large new feature in a project that already exists. Same idea as kickoff, smaller: understand the feature, write it down, get approval, then build. No code until the feature brief is approved.

Use it when the change spans several files or areas, changes data or an API, or the user isn't sure how it should work. For a small, clear change, just build it with `craft`.

## 1. Learn the project first

Before asking anything, in one pass:

- Read `CLAUDE.md` (or `AGENTS.md`), `PROJECT_BRIEF.md` and `DESIGN.md` if they exist, plus any brief in `docs/features/` that overlaps this one (extend it rather than starting a rival).
- Find the code the feature will touch. Use the Explore subagent or targeted searches; don't read whole folders.
- Note the project's verification depth and commands in `CLAUDE.md`.

Summarize in 3 to 5 lines: where this feature lives, what it touches, and anything that makes it risky.

## 2. A short interview

At most 8 questions, one at a time, each with your recommended answer (`AskUserQuestion` when available). Skip anything the code or the user already answered.

1. **The problem**: who needs this, and what can they do afterwards that they can't now?
2. **Done means**: 2 or 3 observable outcomes.
3. **Out of scope**: what this feature deliberately won't do.
4. **Experience**: the key flow, states (empty, loading, error) and any design references. Update `DESIGN.md` if visuals change.
5. **Data and interfaces**: new or changed data, API endpoints, migrations, third-party services.
6. **Risk**: what could break for existing users, and how bad would that be?
7. **Rollout**: everyone at once, behind a feature flag, or staged? Production projects only.
8. **Proof**: which checks must pass (from the verification depth), plus the new tests this feature needs.

If it bundles several independent capabilities, show a capability map and ask which ships first. Park the rest in the feature brief's "Later" list.

## 3. Write the feature brief

Fill `feature-brief-template.md` (next to this file) and save it as `docs/features/<short-name>.md`. Show it and wait for approval. If `PROJECT_BRIEF.md` exists, add one dated line to its Key decisions pointing to the feature brief.

## 4. Prepare

- Ask whether to work on a new branch (recommend one, named after the feature).
- Build with what the project already uses. Bring in a new library or service only for a need nothing in the project covers, and ask first.
- If the feature does need a new stack piece (payments, a database, a UI kit), run `/shop refresh` for that need only.
- Add any new verification commands to `CLAUDE.md`.

## 5. Plan and build

Break it into tasks, each with an acceptance check ("done when…"), how it'll be verified, and the files it touches (about five at most). Build in vertical slices with `craft`. Bugs found along the way get regression tests.

If the work spans sessions, keep the feature brief's **Progress** section current: what's done, what's next, anything a fresh session must know. Only flip an acceptance item to passing after its check ran. A new session reads the brief, then `git log`, before anything else.

## Finish

Before marking it shipped, run the independent review from the `craft` skill, with the commit the feature started from as the base and the feature brief as the acceptance checks. Then set the feature brief's status to shipped with today's date. Run `context-check.sh` (next to this file); if the feature changed commands, conventions or gotchas, propose the `CLAUDE.md` or `.claude/rules/` update as a diff. Summarize what shipped against "done means", which checks ran and their results, and anything left in "Later". If the project is heading to users, suggest `/launch`.
