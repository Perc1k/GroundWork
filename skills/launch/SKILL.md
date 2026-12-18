---
name: launch
description: Prepares a project for its first release or a major update, and walks through the right checks for its quality bar, from pre-release tests to deployment, rollout and monitoring. Produces a launch checklist, runs the safe checks, and stops for approval before anything touches production. Use when the user says they're ready to launch, ship, deploy, release or go live. Not for routine pushes or day-to-day commits.
---

# Launch

Getting from "works on my machine" to "real people use it" without surprises. Launch reads how much the project needs (its quality bar), checks what's in place, fills the gaps, and keeps the user in control of every step that touches production.

**Never deploy, push to production, change DNS, rotate secrets, change feature-flag targeting or send anything to users without the user's explicit go-ahead for that specific step.**

## 1. Work out the bar

Read `CLAUDE.md` (its `## Verification` block and depth), `PROJECT_BRIEF.md` and any feature briefs in `docs/features/`. If there's no stated quality bar, ask one question: is this a prototype for friends, a portfolio piece, or production for real users? Recommend one based on what you see.

Find out, from config files first and only then by asking: where it's hosted, how it deploys today, the error tracker, analytics and feature-flag provider (if any), and whether there's a staging environment.

## 2. Build the checklist

Use the verification ladder in `catalog.md` (next to this file, section "6. Verification") to pick tools. Every bar gets the "Always" items; each later stage applies from the bar shown.

**Always**
- All `## Verification` commands pass on the exact commit going out.
- No secrets in the repo or the client bundle. Check that no `.env` file is tracked (`git ls-files | grep -E '(^|/)\.env'`), run `gitleaks detect` or `trufflehog git file://.` if either is installed (ask before installing), and search the build output for key-shaped strings (`sk_live`, `AKIA`, `ghp_`, `PRIVATE KEY`). Public env prefixes (`NEXT_PUBLIC_`, `VITE_`, `EXPO_PUBLIC_`) end up in the browser: none may hold a secret.
- No known-vulnerable dependencies at high or critical severity (`npm audit --omit=dev`, `pip-audit`, `cargo audit` or the stack's equivalent). Upgrade or note why each remaining one is safe.
- The main flow works in a production build, not only the dev server.
- The agent's context is current: `context-check.sh` (next to this file) passes. Suggest the user also run `/doctor prompt-audit` (Claude Code 2.1.283 or later) for stale or contradictory instructions.
- An independent review (the `craft` skill's, with the last release tag or first commit as the base) has no open blockers or should-fixes, or the user has accepted each one that remains.
- A way back: the previous version can be restored (host rollback, a git tag, or a flag switch), and the user knows how.

**Portfolio and up**
- Accessibility and performance checks on the main pages (catalog: accessibility, web-quality-audit, core-web-vitals).
- Error tracking is installed and a test error shows up.
- A short README or about page explains what it is.
- Page titles, descriptions and a social preview image, so shared links look right; a real 404 page; a favicon.

**Production**
- Security review of anything touching auth, uploads, payments or user data (security-review, semgrep).
- Load test against staging for anything with real traffic (k6). Never load-test production or hosts the user doesn't own.
- Staged rollout or a feature flag for risky changes, with a kill switch.
- Monitoring and alerts for errors and the main flow, and someone who will see them.
- Database migrations tested on a copy, with a rollback path, and a backup taken before they run.
- If it collects personal data or payments: a privacy policy and terms the user has approved, and consent where the law requires it. Flag these for the user; don't write legal text as final.

Show the checklist as a table: item, status (done, missing, not needed), and how it'll be checked. Mark which items need a skill the project lacks; offer `/shop refresh` to add them.

## 3. Run the safe checks

Run everything that's read-only or local: the verification commands, the production build, the secret search, accessibility and performance audits against local or preview builds, and staging load tests if the user approves. Show real results. Fix what fails, with regression tests, then re-run.

## 4. Release, step by step

Propose the release as numbered steps (tag, deploy to staging or preview, smoke check, promote or roll out, watch errors). Ask before each step that touches production, and report the result before moving on. If anything looks wrong, stop and offer the rollback.

## 5. After release

- Check the error tracker and the main flow shortly after release, and again after real traffic.
- Turn production errors into regression tests (catalog: sentry-debug-issue).
- Remove flags that are fully rolled out.

## Finish

Write `docs/launches/<YYYY-MM-DD>.md`: what went out (commit or tag), the checklist with results, how to roll back, and anything deferred. Add a dated line to `PROJECT_BRIEF.md`'s Key decisions if it exists.
