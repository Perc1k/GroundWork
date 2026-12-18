# <Project name>

<One sentence: what this is.> <Only if PROJECT_BRIEF.md exists:> Scope and decisions live in `PROJECT_BRIEF.md`; read it before non-trivial changes.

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

## Stack and structure
- <framework, language, key libraries>
- <where things live: one line per top-level folder>

## Conventions
- <naming, file layout, state management, styling approach>
- Follow existing patterns in the codebase over generic best practice.
- Keep diffs small; no dead code; comments explain why, not what.

## Skills for this project
<One line each: `/skill`: when to use it here. Slash-only skills must say when to type them.>

## Decisions
<Only if there's no PROJECT_BRIEF.md:> Record decisions here, one line each with date and reason.
