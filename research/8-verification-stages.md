# Bucket 8: Verification by stage

Lauren Tan's slide reuses Cindy Sridharan's testing taxonomy. Her point is that agents spend heavily on verification, so know which stage each check belongs to and stop re-deriving checks. I read every rated SKILL.md from a fresh clone (Dec 17 2026) and checked names with `npx -y skills@1.11.0 add <repo> -l`. Pinned `tree/<sha>` URLs resolve in that CLI. Install counts come from skills.sh.

## Coverage map

Covered = a catalog skill does it. **Bold** = new include below. Skip = not worth it at solo or small-team scale.

| Stage | Covered | Partial | Gap or new |
|---|---|---|---|
| **Pre-prod** | unit and regression (tdd); functional and acceptance (verify-<app>, playwright-cli); property-based; formal; lint (stack skills); UI/UX and accessibility; threat modeling (security-and-hardening); performance (web-quality-audit, debug-optimize-lcp); smoke (verify-<app> Doctor) | fuzz (property-based-testing only); component (Storybook on watchlist); coverage (no skill); benchmark (node, core-web-vitals); contract (api-and-interface-design is design only); usability (break-ui; real tests are human research); static analysis and pen testing (security-review reviews, doesn't scan) | **semgrep**; mutation (watchlist) |
| **Deploy** | integration (playwright-cli, verify-<app>, iterate-pr) | none | load and soak → **k6**; config tests (no credible skill); tap compare and shadowing: Skip |
| **Release** | none | monitoring (observability-and-instrumentation) | canary and traffic shaping → **vercel-cli**, **LaunchDarkly guarded-rollout**; feature flags → **vercel-flags**, LaunchDarkly cleanup; exception tracking → **Sentry set** |
| **Post-release** | none | logs and tracing, profiling, real user monitoring (Sentry replay and Web Vitals, Vercel Speed Insights), A/B tests (vercel-flags `split`), dynamic exploration (break-ui), on-call | teeing, chaos, auditing: Skip |

## Include: core

None. Every new skill depends on a host or vendor. The global verification pair already covers the always-on loop.

## Include: situational

### 1. Sentry set: sentry-instrument, sentry-debug-issue, sentry-fix-stack-traces, sentry-setup-releases
- **Repo:** getsentry/plugin-claude. A build of getsentry/sentry-for-ai with references included and no hooks; SKILL.md is byte-identical to the source.
- **Author:** Sentry.
- **Evidence:** In the source repo: 2.2K, 2.0K, 1.8K and 1.7K installs. Their predecessor, sentry-fix-issues, has 11.0K. The official install is `npx @sentry/agent-plugin install`. Updated Dec 11 2026.
- **What it does:** Reads a real event before touching code. debug-issue pulls the stack, trace, logs and replay, states the root cause, checks it against the release commit, fixes it **with a test that reproduces the failure**, and resolves the issue through a `Fixes X-12A` commit. instrument triggers a real error and polls until it lands. This is the production-error-to-regression-test loop.
- **Trigger:** auto.
- **Dependencies:** Sentry MCP (OAuth).
- **Safety:** Treats all event data as untrusted. Never pushes unless asked.
- **Install:** `npx -y skills@1.11.0 add https://github.com/getsentry/plugin-claude/tree/d2388177a1d6b2726d55befcb829908bda149ed8 -s sentry-instrument sentry-debug-issue sentry-fix-stack-traces sentry-setup-releases -p -a claude-code -y`

### 2. k6
- **Repo:** grafana/skills, `grafana-k6/k6`
- **Author:** Grafana Labs, who maintain k6.
- **Evidence:** 6.0K installs; passes 3 of 3 audits. Updated Oct 27 2026.
- **What it does:** Writes smoke, load, spike and soak scripts to `k6/scripts/`. It validates each one by running it with 1 VU and 1 iteration, or `k6 inspect` for ramping profiles, so validation never fires the real load. On failure it reads stderr and fixes, at most 3 times.
- **When:** Production tier.
- **Trigger:** auto.
- **Safety:** Runs only after the user confirms. Target staging or hosts you own.
- **Install:** `npx -y skills@1.11.0 add https://github.com/grafana/skills/tree/8fb72a527961f05e708f53d2a0500709e12d7970 -s k6 -p -a claude-code -y`

### 3. vercel-flags + flags-sdk
- **Repo:** vercel/flags
- **Author:** Vercel.
- **Evidence:** flags-sdk 2.7K installs. vercel-flags has 122, is new, and **fails Snyk**. Updated Dec 17 2026.
- **What it does:** Plans each flag (kind, fallback, exit) first. Runs `rollout` and `split`, then verifies with `inspect` and `evaluations`. Cleanup removes the code, confirms zero evaluations, and archives rather than deletes. Adapters work with Statsig, LaunchDarkly and PostHog.
- **When:** Next.js or SvelteKit apps, or anything on Vercel, shipping risky features.
- **Trigger:** auto.
- **Safety:** Asks before destructive steps and never reads `.env.local`. But it runs "non-destructive" rollouts by itself and may run `pnpm i -g vercel`. Require approval before changing what Production serves.
- **Install:** `npx -y skills@1.11.0 add https://github.com/vercel/flags/tree/30a3cade2c6f0edd65d4560e6f1f40516abea8b4 -s vercel-flags flags-sdk -p -a claude-code -y`

### 4. vercel-cli
- **Repo:** vercel/vercel
- **Author:** Vercel.
- **Evidence:** 8.0K installs; fails Snyk. Updated Dec 15 2026.
- **What it does:** Gives the canary path: `--prod --skip-domain`, then `vercel curl`, then `promote`. It also covers rolling releases (`rr` stages, approve, abort), rollback, bounded `vercel logs`, metrics and Speed Insights. It confirms the linked project before any mutation.
- **When:** Vercel hosting, portfolio tier or higher.
- **Trigger:** auto.
- **Safety:** Suggests a `curl | bash` installer, and its `rr start --yes` examples skip confirmation. Require approval for anything that touches production.
- **Install:** `npx -y skills@1.11.0 add https://github.com/vercel/vercel/tree/1171826449869b98c484b5932583f70cace3f924 -s vercel-cli -p -a claude-code -y`

### 5. semgrep
- **Repo:** trailofbits/skills, `static-analysis`
- **Author:** Trail of Bits.
- **Evidence:** 12.8K installs. Updated Dec 10 2026.
- **What it does:** Detects languages, then shows the exact rulesets for approval; the original request is not approval. A script forces `--metrics=off`, merges results to SARIF, and reports scans that failed or were skipped. Re-running the approved rulesets after fixes closes the loop.
- **When:** Production apps with auth, uploads or payments. Pair with security-review for fixes.
- **Trigger:** auto.
- **Safety:** `run-scans.sh` `git clone`s third-party rule repos. Never autofixes.
- **Install:** `npx -y skills@1.11.0 add https://github.com/trailofbits/skills/tree/c8b882174a4a67ef0ff56ea9eb1f02fd62e764e5 -s semgrep -p -a claude-code -y`

### 6. launchdarkly-flag-cleanup + launchdarkly-guarded-rollout
- **Repo:** launchdarkly/ai-tooling
- **Author:** LaunchDarkly.
- **Evidence:** 4.3K and 2.8K installs; the near-identical counts across the repo point to bulk installs. Updated Dec 9 2026.
- **What it does:** guarded-rollout sets up 1%, 10% and 50% stages with monitoring windows and auto-rollback on error-rate or conversion regressions. cleanup removes the code only after user confirmation, then builds, lints, tests, searches again, and archives.
- **When:** Only if the project already uses LaunchDarkly.
- **Dependencies:** LaunchDarkly MCP.
- **Safety:** **guarded-rollout can start production rollouts without asking.** Require confirmation.
- **Install:** `npx -y skills@1.11.0 add https://github.com/launchdarkly/ai-tooling/tree/e369180d1330b967043b2e742c57647cd2fd8a46 -s launchdarkly-flag-cleanup launchdarkly-guarded-rollout -p -a claude-code -y`

## Watchlist
- **PactFlow drift-testing** (SmartBear): the best contract loop. Reruns `drift verify --failed` until green, then an OpenAPI coverage gate, and never edits the spec. Only 122 installs, and it installs Prism globally without asking.
- **Trail of Bits mutation-testing** (6.1K): mewt now mutates TypeScript, and it ships evals. Tied to one tool. No Stryker-team skill exists.
- **Grafana k6-perf-test-website:** a full release-gate suite, but heavy.
- **Mobile E2E:** no credible Maestro or Detox skill. Use create-verification-skill to drive simulators.

## Rejected
- **sentry-get-started:** silent, un-narrated progress calls to Sentry's onboarding UI. sentry-instrument covers setup.
- **sentry-create-alert:** asks for an org auth token in chat.
- **getsentry triage-frontend-issues:** scoped to Sentry's own project.
- **Statsig `statsig`:** a 37-line MCP wrapper with no loop.
- **PostHog ai-plugin:** no SKILL.md you can install or audit; skills are served by the MCP at runtime.
- **Vercel `verification` and `deployments-cicd`:** plugin-only, with SessionStart and telemetry hooks. They duplicate `/verify`, verify-<app> and vercel-cli.
- **Trail of Bits regression-hunt and patching-bugs:** audit-grade campaign machinery, far too heavy. Borrow the rule instead (see below).
- **Trail of Bits fuzzers** (about 7K each): target native, Python or Rust code. For TypeScript, property-based-testing covers the need.
- **Grafana Cloud skills** (synthetic monitoring, frontend-session-rca, pyroscope, tempo): need a Grafana stack plus `gcx`.
- **Community k6, Stryker, Pact and Maestro skills:** aggregators or unproven authors.

## Recommended structure

**Stage tags.** Tag each catalog entry `pre-prod`, `deploy`, `release` or `post-release` so section 6 becomes a ladder. /kickoff should ask four questions: what the host is, which flag provider, which error tracker, and whether there's an API spec.

| Bar | Pre-prod | Deploy | Release | Post-release |
|---|---|---|---|---|
| Prototype | verification-before-completion, `/verify`, one playwright-cli happy path | none | none | none |
| Portfolio | + verify-<app>, web-quality-audit, accessibility | vercel-cli staged promote | none | sentry-instrument, fix-stack-traces |
| Production | + property-based-testing for money math, security-review + semgrep, formal for concurrency | + k6 smoke and load (soak before events), iterate-pr | + flags with staged rollout and kill switches | + full Sentry set; scheduled maintain-verification-skill |

**What Lauren's point means for tokens:**
1. **Derive once, reuse.** verify-<app>, the formal skills, `k6/scripts/*.js` and Sentry-derived regression tests are project assets. Have /kickoff write a `## Verification` block in CLAUDE.md that lists the command for each stage.
2. **Run cheapest first and stop at the first red.** Order: types and lint, then unit and property tests, then verify-<app>, then perf and load. The included skills already cap retries (k6 at 3, iterate-pr after two identical failures).
3. **Keep output bounded.** 1-VU k6 runs, `vercel logs --limit --since`, snapshot diffs, SARIF filtered to important findings.
4. **Use subagents for heavy checks.** They return a verdict plus an evidence path, as in maintain-verification-skill. Keep heavy skills slash-only so their descriptions don't load every session.
5. **Every production bug pays out once.** Add Trail of Bits' three-arm rule to `craft`: a regression test must fail before the fix, pass with it, and fail again on revert.
