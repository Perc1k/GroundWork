# <Project name>

<One sentence: what this is.> <Only if PROJECT_BRIEF.md exists:> Scope and decisions: `PROJECT_BRIEF.md`. Read it before non-trivial changes.
<!-- Context layer: keep this file under 100 lines. Only what the code doesn't show. See context-layer.md. -->

<!-- groundwork:commands:start -->
## Commands
- Dev: `<command>`
- Test: `<command>`
- Typecheck / lint: `<command>`
- Build: `<command>`

## Verification
Depth: <prototype | portfolio | production>. Run cheapest first and stop at the first failure. Show results before calling any task done.
1. Types and lint: `<command>`
2. Unit and property tests: `<command>`
3. App check: `<verify-<app> skill or e2e command>`
4. <Portfolio and up: accessibility / performance command>
5. <Production: load test against staging, release and rollout steps, error-tracker checks>
<!-- groundwork:commands:end -->

## Conventions
<Only what the code doesn't already show: a decision that looks wrong but is deliberate, a pattern to copy, a thing never to do. Area-specific conventions go in `.claude/rules/<area>.md` with `paths:`.>
- Follow existing patterns in the codebase over generic best practice.

## Gotchas
<Non-obvious traps: setup quirks, flaky tests, environment needs. Delete this section if there are none.>

## Docs
<Pointers by path, one line each: `DESIGN.md` for visual rules, `GLOSSARY.md` for domain terms, `docs/features/` for feature briefs. If the framework ships version-matched docs, point to them here.>

<!-- groundwork:skills:start -->
## Skills for this project
<One line each: `/skill`: when to use it here. Slash-only skills must say when to type them.>
<!-- groundwork:skills:end -->

## Compact instructions
When compacting, keep: the current task and its acceptance checks, decisions made this session, files changed, and failing checks. Drop exploration that led nowhere.
