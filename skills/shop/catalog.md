# Skill catalog

Contents: [How to read this](#how-to-read-this) · [0. Global core](#0-global-core) · [1. Code craft](#1-code-craft-by-stack) · [2. Architecture and backend](#2-architecture-and-backend) · [3. Mapping and context](#3-mapping-and-context) · [4. Token efficiency](#4-token-efficiency) · [5. Design and frontend](#5-design-systems-and-frontend) · [6. Verification](#6-verification) · [7. Workflow packs](#7-workflow-packs-and-extras) · [Pick one per job](#pick-one-per-job) · [Watchlist](#watchlist)

## How to read this

- **Evidence.** Sections 1 to 6 come from the research reports in `research/` (December 2026), held to `research/RUBRIC.md`: proven author, real evidence, instructions read in full, safe, maintained, adds something new. Most candidates failed. Section 0 is documented in `research/0-core.md`; later additions in `research/8-verification-stages.md` and `research/9-final-sweep.md`. Section 7 holds the maintainer's picks and packs, read but not benchmarked.
- **Install pattern** (project scope, pinned): `npx -y skills@1.11.0 add <owner/repo>@<sha> -s <skill> -p -a claude-code -y`. Get the sha with `git ls-remote https://github.com/<owner/repo> HEAD` and read that commit before installing.
- **Trigger.** *auto*: the agent loads it when relevant. *slash*: it only runs when typed, so the project `CLAUDE.md` must say when to type it.
- **Bold flags** are risks `/shop` must explain before installing.
- **Install counts** inside one repo are often near-identical (pstack, addyosmani, prisma). That signals whole-repo installs: treat counts as repo popularity, not per-skill proof.

---

## 0. Global core

Installed on every project by `bootstrap.sh --core`, pinned in `skills.lock`. Don't reinstall per project.

| Skill | Source | Job | Trigger |
|---|---|---|---|
| kickoff, retrofit, shop, craft | GroundWork | Start or retrofit projects, pick skills, quality bar | auto |
| tdd + codebase-design | mattpocock/skills | Test-first vertical slices behind deep, small interfaces. `tdd` needs `codebase-design`, and mentions `code-review` (section 6). | auto |
| domain-modeling | mattpocock/skills | Keeps `GLOSSARY.md` and `docs/adr/` current as decisions settle | auto |
| systematic-debugging | obra/superpowers | Root cause before fixes. Ships `find-polluter.sh`, which runs the project's own tests file by file. | auto |
| verification-before-completion | obra/superpowers | No "done" without running the proof | auto |
| claude-md-improver | anthropics/claude-plugins-official | Scores and patches CLAUDE.md; edits only after approval. Leans toward adding, so give it a line budget. | auto |
| frontend-design | anthropics/skills | Distinctive visual direction, no templated AI look | auto |
| web-design-guidelines | vercel-labs/agent-skills | About 100 testable UI rules (a11y, focus, forms, motion, type), `file:line` findings, no network | auto |
| emil-design-eng | emilkowalski/skills | Motion and interaction craft from Emil Kowalski. Long (678 lines), loads only for UI work. | auto |
| reframe, sharpen, unslop | cursor/plugins (Lauren Tan's pstack) | Expert vocabulary, deeper asks, de-slopped prose | slash |
| create-verification-skill, maintain-verification-skill | backnotprop/pstack | Builds and maintains a project-specific `verify-<app>` skill plus a feature map, run end to end before handoff. **Mirror of Lauren Tan's pstack** (sponsored by Plannotator), used because it adapts these two to write Claude Code skill folders; the official copies write to `.cursor/skills`. | slash |
| ast-grep-outline | ast-grep/agent-skill | Outline code before reading it. Only installed if the `ast-grep` CLI exists. No paired A/B yet. | auto |

**Optional swap, `--core --impeccable`:** `impeccable` (pbakaus/impeccable) replaces `frontend-design`. It's the stronger design tool: 24 sub-commands, a hard craft floor (contrast, measure, required states), a 63-rule slop detector, DESIGN.md generation. **Flags:** downloads a native engine on first use, verified against checksums from the same repo (protects the download, not against a bad commit); `hooks on` writes hooks into `~/.claude/settings.json` or `.claude/settings.local.json`; live mode injects a localhost script into your dev pages; skills.sh shows Snyk Fail and Socket Warn, which match that behavior; GroundWork's audit found nothing hidden (see `research/10-security-audit.md`). Contacts `impeccable.style` for design suggestions even with telemetry off; set `IMPECCABLE_OFFLINE=1` to stop it. Never install both.

---

## 1. Code craft, by stack

Pick by the project's language. These give `craft` concrete per-stack rules.

| Stack | Skill | Source | Use when | Notes |
|---|---|---|---|---|
| React | vercel-react-best-practices | vercel-labs/agent-skills | Any React app | 70 impact-ranked performance rules, React 19 |
| React | vercel-composition-patterns | vercel-labs/agent-skills | Component APIs, design systems | Compound components, no boolean-prop sprawl |
| Next.js | *(no skill)* | Next.js | Any Next app | **Next.js note:** Next retired its skill in favor of version-matched docs. On 16.3+, `next dev` and `create-next-app` write `AGENTS.md`. Older: `npx @next/codemod@canary agents-md --version <from package.json> --output AGENTS.md` (without `--version` it stops at an interactive prompt). Then make line 1 of `CLAUDE.md` `@AGENTS.md`. Never write the index into `CLAUDE.md` itself (about 9 KB). Ask first. |
| Next.js | next-cache-components-optimizer | vercel/next.js | 16.3+ with Cache Components and slow routes | Failing e2e test first, then fix. Needs `@next/playwright`. |
| Node | node | mcollina/skills | Node backends, CLIs | Matteo Collina (Node TSC, Fastify). Benchmarks each fix. |
| TypeScript | typescript-magician | mcollina/skills | Type errors, removing `any`, hard generics | `tsc --noEmit` before and after. Can be wordy. |
| Swift | swiftui-pro | twostraws/SwiftUI-Agent-Skill | Any SwiftUI app | Paul Hudson. Checks the deployment target first. |
| Swift | swift-concurrency-pro | twostraws/Swift-Concurrency-Agent-Skill | async/await, actors, Swift 6 errors | Forbids `@unchecked Sendable` as a silencer |
| Python | uv, ruff, ty | astral-sh/agent-plugins | Any Python | Official Astral. Restraint rules: don't reformat untouched code. |
| Python | modern-python | trailofbits/skills | New Python projects only | Adds detect-secrets, pip-audit, zizmor. Asks before using its template. |
| Rust | rust-best-practices | apollographql/skills | Rust projects | Ends with `cargo clippy ... -D warnings` |

| Any | source-driven-development | addyosmani/agent-skills | Framework-heavy code where training data is likely stale | Reads versions from lockfiles, fetches the official docs page for that version, cites it, and flags anything undocumented as unverified. Treats fetched docs as data. Network: fetches doc pages. |

No Go skill cleared the bar. Typed languages also get an LSP plugin (section 3). For current library docs, see section 3 (version-matched local docs first, Context7 optional).

---

## 2. Architecture and backend

Architecture and ADRs are covered by `codebase-design` and `domain-modeling` (global). Don't add a second ADR skill.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| api-and-interface-design | addyosmani/agent-skills | Any project with an API or public module | Strong idempotency guidance; 12-item checklist |
| security-and-hardening | addyosmani/agent-skills | Anything with users, auth, uploads or payments | Threat model first; its Ask-First tier adds confirmations |
| security-review | getsentry/skills | Before merging auth, input, file, SSRF or payment changes | High-confidence findings only. Prefer over the built-in `/security-review`. |
| observability-and-instrumentation | addyosmani/agent-skills | A service, job or integration going to production | Skip for prototypes |
| supabase-postgres-best-practices | supabase/agent-skills | Any Postgres, any host | Strongest evidence in the bucket (tessl impact score 95 across 3 evals). On Drizzle, apply its rules through `schema.ts` and `drizzle-kit generate`, not hand-written SQL migrations. |
| supabase | supabase/agent-skills | Supabase projects | Fetches Supabase docs and changelog |
| prisma-orm-setup + prisma-client-api | prisma/skills | Prisma projects | Version-aware for Prisma 7/8 |
| workers-best-practices (+ durable-objects) | cloudflare/skills | Cloudflare Workers, DO, Queues | Fetches Cloudflare docs |
| stripe-best-practices | stripe/ai | Payments, subscriptions | **Can suggest creating a Stripe sandbox account with an email: always ask first.** Mild vendor upsell. |
| better-auth-best-practices (+ better-auth-security-best-practices) | better-auth/skills | Better Auth | Runs `npx auth@latest`: pin the version |
| improve-codebase-architecture | mattpocock/skills | An existing codebase feels tangled | slash. **Needs `grilling`**, which conflicts with kickoff (see "Pick one per job"). |

No Drizzle-team skill exists.

---

## 3. Mapping and context

GroundWork's context layer (`skills/kickoff/context-layer.md`) decides what goes where: a small always-loaded `CLAUDE.md`, path-scoped rules, docs pointed to by path, and `context-check` to keep it true. Kickoff and retrofit set it up. `claude-md-improver` and `domain-modeling` (global) help maintain it. Evidence: `research/11-context-native.md`, `research/12-context-external.md`.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| agents-md | getsentry/skills | Repo shared with Codex, Cursor or Copilot, or a bloated CLAUDE.md that needs a rewrite | Makes CLAUDE.md a symlink to AGENTS.md and adds a commit-attribution section; drop either if unwanted. Overlaps the global improver: use it for the one rewrite, then let the improver maintain. |
| documentation-and-adrs | addyosmani/agent-skills | Older repo with docs of unknown freshness | Use only its git-based doc-drift check; let domain-modeling own ADRs. (Research split: bucket 3 included it, bucket 2 rejected it as a second ADR scheme.) |
| repomix-explorer | yamadashy/repomix | Mapping someone else's repo (a dependency or reference) | Runs unpinned `npx repomix@latest`; write output to /tmp |
| handoff | mattpocock/skills | Long sessions you want to continue fresh | slash |
| grill-with-docs | mattpocock/skills | Big projects wanting glossary and ADRs from the interview | slash. **Needs `grilling` and `domain-modeling`.** `grilling` conflicts with kickoff. |

**For "where does X live", use LSP plugins, not a skill** (kickoff and retrofit offer one for the main language; no benchmark yet, but official and cheap): `/plugin install typescript-lsp@claude-plugins-official` (also `pyright-lsp`, `gopls-lsp`, `rust-analyzer-lsp`). Each needs its language server installed, for example `npm i -g typescript-language-server typescript`.

**For current library docs, prefer version-matched local docs** (Next.js ships them in the package and writes an `AGENTS.md` index): a pointer the agent always sees beat a docs skill 100% to 53% in Vercel's evals. **Context7 (Upstash MCP server) is optional:** `claude mcp add --transport http context7 https://mcp.context7.com/mcp`. **Flags:** measured results are mixed (vendor benchmark positive, an independent 10-question test negative); queries go to Upstash's hosted service; it had a prompt-injection vulnerability (ContextCrush), and our research found one of its pages addressing instructions to AI agents. Pairs with `source-driven-development` (section 1).

No feature- or code-map skill cleared the bar, and repo overviews didn't help agents find files in paired tests (ETH Zurich), so GroundWork writes no map file. `create-verification-skill` (global) writes a per-feature map as part of its harness, where it earns its keep.

---

## 4. Token efficiency

Most token-saving tools didn't save money in paired tests. Cost is mostly the conversation re-read every turn, so what works is fewer turns, less always-loaded context, and narrower reading. Those habits are in the global `CLAUDE.md` block.

| Tool | Source | Use when | Notes |
|---|---|---|---|
| Lean mode | JetBrains/benjamin-plus-skill (vendored in `hooks/`, MIT) | You want lower cost every session | `LEAN_MODE="on"` in `config.local.sh`, needs `--hook`. JetBrains' paired tests on Sonnet at low effort: −17.9% median cost in one run, −10% (not significant) in another; likely less on Opus at high effort. Works only as a hook, not a skill. The hook adds a precedence line so it never overrides tests or the ask-before-installing rule. |
| ast-grep | ast-grep/agent-skill | Large codebases, codemods, "find every X without Y" | Needs the `ast-grep` CLI. Tests each rule before running it. |
| session-report | anthropics/claude-plugins-official | A project's bill feels high after a few weeks | Reads `~/.claude/projects` (read-only). Try the built-in `/usage` first. |

**Built into GroundWork, not installed per project:**
- **Explore on Haiku** (`bootstrap.sh --fast-explore`): Claude Code's codebase searches go to its Explore subagent, which runs on the session's strong model by default. A user-level `Explore` agent overrides it; Anthropic suggests `model: haiku` for simple subagent work.
- **Speed setup** (`speed-setup.md`, offered by kickoff and retrofit): pre-approved safe commands, a format-after-edit hook, and path-scoped rules for big repos.

Rejected after measurement: caveman, rtk, context-mode, claude-mem (`research/4-token-efficiency.md`).

---

## 5. Design systems and frontend

The global design set (`frontend-design` or `impeccable`, `web-design-guidelines`, `emil-design-eng`) covers most UI work. Keep **one `DESIGN.md` at the repo root**; Impeccable, shadcn and Emil's skills all read or write it.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| shadcn | shadcn/ui | Project has `components.json` or adopts shadcn/ui | **Runs `npx shadcn@latest info` every time it loads and pre-approves unpinned `npx shadcn@latest`** (Socket Fail). Asks before registry changes. |
| figma-design-to-code | figma/mcp-server-guide | Designs live in Figma and the Figma MCP is connected | Skip if the Figma plugin already serves these skills. View and Collab seats get about 20 MCP calls a month (see Figma's rate-limits page). |
| figma-generate-library (+ figma-use) | figma/mcp-server-guide | Building or syncing a design system in Figma from code | Needs `figma-use`. Writes to the Figma canvas. |
| vercel-composition-patterns | vercel-labs/agent-skills | Designing component APIs | (also section 1) |
| accessibility | addyosmani/web-quality-skills | Public sites, WCAG matters | Audit, fix, re-audit through Chrome DevTools MCP |
| review-animations | emilkowalski/skills | Before shipping motion-heavy UI | slash. Strict reviewer. |
| break-ui | emilkowalski/skills | A screen has only seen demo data | Reports breaks first; changes nothing until asked |
| mobile-native | emilkowalski/skills | PWAs, mobile-first web | Never disables zoom |
| design-taste-frontend (Taste Skill) | Leonxlnx/taste-skill | Marketing sites and landing pages that must not look AI-made | Picks layout, palette and type by the kind of business, bans invented reviews and figures, and runs a real-browser check at four widths. **Installs a Stop hook that runs a Node check after every response (up to three fix rounds); does live web searches for stand-in photos. v2 is marked experimental: pin a commit, or install `design-taste-frontend-v1`.** Overlaps Impeccable; pick one for a project. Sponsored by Emil Kowalski's animations.dev and the Vercel OSS program. |

On motion, Emil's skills win; on visual direction, Impeccable or frontend-design wins. web-design-guidelines (static), Addy's accessibility (rendered page) and Impeccable's audit work at different levels and coexist. Emil's `prototype` shares a name with mattpocock's: install with `--rename emil-prototype` if you want both. No official Tailwind Labs or Motion skill exists.

---

## 6. Verification

Organized by stage, after Cindy Sridharan's testing taxonomy (the slide Lauren Tan uses to show how much agent effort goes to verification). Evidence: `research/6-validation-loops.md` and `research/8-verification-stages.md`.

### The ladder

Kickoff picks a column from the project's quality bar and writes a `## Verification` block into `CLAUDE.md`, one command per stage. Each row adds to the one above it.

| Bar | Pre-production | Deploy | Release | Post-release |
|---|---|---|---|---|
| **Prototype** | lint, typecheck, one smoke or happy-path e2e (`verification-before-completion`, playwright-cli) | none | none | none |
| **Portfolio** | + `verify-<app>` (`/create-verification-skill`), unit tests on core logic, web-quality-audit, accessibility | staged promote (vercel-cli, if on Vercel) | none | error tracking (sentry-instrument, sentry-fix-stack-traces) |
| **Production** | + property-based tests for money and parsing, security-review + semgrep, formal verification for concurrency | + k6 smoke and load (soak before big events), iterate-pr | + feature flags with staged rollout and kill switches | + the full Sentry set, scheduled `/maintain-verification-skill` |

Kickoff asks four questions to fill the later stages: where it's hosted, which flag provider (if any), which error tracker, and whether there's an API spec.

**Releases:** GroundWork's `/launch` turns this ladder into a release checklist for the project's bar and asks before every production step.

### Keeping verification cheap

1. **Derive once, reuse.** `verify-<app>`, k6 scripts, formal models and production-bug regression tests are project assets, listed in `CLAUDE.md`. Agents run them instead of working out how to check each time.
2. **Cheapest first, stop at the first red:** types and lint, then unit and property tests, then `verify-<app>`, then performance and load.
3. **Bounded output:** 1-VU k6 validation runs, `vercel logs --limit --since`, snapshot diffs, SARIF filtered to important findings.
4. **Heavy checks in subagents** that return a verdict and an evidence path.
5. **Every production bug pays once:** a regression test must fail before the fix, pass with it, and fail again if the fix is reverted (in `craft`).

### Pre-production

| Skill | Source | Use when | Flags |
|---|---|---|---|
| playwright-cli | microsoft/playwright-cli | Any web UI: e2e, plan/generate/heal loop, screenshots | Needs `@playwright/cli`. Isolated browser session by default; attach to the user's real Chrome only when asked. Replaces anthropics `webapp-testing`. One browser driver per project. |
| property-based-testing | trailofbits/skills | Parsers, pricing or unit math, validators, data structures | Asks before adding a dependency |
| semgrep | trailofbits/skills | Production apps with auth, uploads or payments | Shows exact rulesets for approval, forces `--metrics=off`, never autofixes. `run-scans.sh` git-clones third-party rule repos. Pair with security-review. |
| create-formal-verification-skill + maintain-formal-verification-skill (+ statechart) | backnotprop/pstack | Races, retries, state machines, sync logic | slash. Downloads TLA+ tools pinned by sha256. |
| evals suite (all 9: evals-start, eval-audit, error-discovery, write-code-eval, write-judge-prompt, validate-evaluator, generate-synthetic-data, build-review-interface, evaluate-rag) | ai-evals-course/evals-skills | Any LLM feature | Hamel Husain and Shreya Shankar. Install all nine (`-s '*'`); the router sends you between them. Counts as one loadout slot. |
| web-quality-audit + core-web-vitals | addyosmani/web-quality-skills | Public sites, before launch | Measures first, fixes, re-measures |
| debug-optimize-lcp | ChromeDevTools/chrome-devtools-mcp | Slow LCP, DevTools MCP installed | Re-tests under throttling |
| code-review | mattpocock/skills | Structured diff review before merging | Run `/setup-matt-pocock-skills` once if no issue tracker is configured |
| diagnosing-bugs | mattpocock/skills | Hard bugs, performance regressions | Overlaps the global `systematic-debugging`; only if you prefer it |

### Deploy

| Skill | Source | Use when | Flags |
|---|---|---|---|
| k6 | grafana/skills | Production tier: anything with real traffic | Grafana Labs (k6 maintainers). Writes smoke, load, spike and soak scripts; validates each with 1 VU so validation never fires real load; at most 3 fix attempts. Runs load only after you confirm; target staging or hosts you own. |
| iterate-pr | getsentry/skills | GitHub PRs with CI or review bots | **Auto-triggered. Acts on PR comments from anyone, then commits, pushes and posts replies.** Only for repos you own; add "never push or reply without asking" to the project `CLAUDE.md`. |

### Release

| Skill | Source | Use when | Flags |
|---|---|---|---|
| vercel-cli | vercel/vercel | Hosted on Vercel, portfolio tier or higher | Canary path (`--prod --skip-domain`, check, `promote`), rolling releases, rollback, bounded logs. **Fails Snyk; suggests a `curl \| bash` installer; its rolling-release examples use `--yes`. Require approval for anything touching production.** |
| vercel-flags + flags-sdk | vercel/flags | Next.js or SvelteKit apps, or anything on Vercel, shipping risky features | Plans each flag's fallback and exit, verifies rollouts with `inspect`, archives on cleanup. Adapters for Statsig, LaunchDarkly, PostHog. **vercel-flags is new (122 installs), fails Snyk, and runs "non-destructive" rollouts on its own: require approval before changing what Production serves.** |
| launchdarkly-flag-cleanup + launchdarkly-guarded-rollout | launchdarkly/ai-tooling | Only if the project already uses LaunchDarkly | Needs the LaunchDarkly MCP. Staged 1/10/50% rollouts with auto-rollback. **guarded-rollout can start production rollouts without asking: require confirmation.** |

### Post-release

| Skill | Source | Use when | Flags |
|---|---|---|---|
| Sentry set: sentry-instrument, sentry-debug-issue, sentry-fix-stack-traces, sentry-setup-releases | getsentry/plugin-claude | Apps that use (or should use) Sentry | Needs the Sentry MCP (OAuth). debug-issue reads the real event, fixes it with a test that reproduces it, and resolves the issue through the commit: the production-error-to-regression-test loop. Treats event data as untrusted; never pushes unless asked. Skip sentry-get-started (silent onboarding calls) and sentry-create-alert (asks for a token in chat). |
| security-review, observability-and-instrumentation | see section 2 | Before release; services going to production | |

**Gaps:** no credible skill yet for visual regression (use playwright-cli screenshots), contract testing (PactFlow drift-testing is on the watchlist), mutation testing (Trail of Bits' is tool-specific), config tests, or mobile e2e (use `/create-verification-skill` to drive a simulator). Tap compare, shadowing, chaos testing and teeing are skipped at small-team scale.

---

## 7. Workflow packs and extras

Read, not benchmarked. Packs bring their own workflow and overlap GroundWork: choose a pack *instead of* the matching GroundWork pieces, not on top.

| Item | Source | Use when | Flags |
|---|---|---|---|
| prototype | mattpocock/skills | Answering a design question with a throwaway build | auto |
| writing-plans, subagent-driven-development, using-git-worktrees | obra/superpowers | Multi-day features, parallel agents | |
| spec-driven-development + planning-and-task-breakdown | addyosmani/agent-skills | You prefer a formal SPEC.md, plan and task files over kickoff's brief | **Auto-triggers on "new project" and "new feature", so it competes with kickoff.** Writes `SPEC.md`, `tasks/plan.md`, `tasks/todo.md`, with approval gates. Kickoff borrows its scope check, deferred list and small-task rule. |
| idea-refine | addyosmani/agent-skills | An idea is still fuzzy, before kickoff | Divergent then convergent ideation, ending in a one-pager with a "Not doing" list, saved to `docs/ideas/` only after you confirm. Its helper script only creates that folder. Kickoff has a lighter version built in. |
| GitHub Spec Kit | github/spec-kit | Teams standardizing on spec-driven development across agents | A CLI (`uvx --from git+https://github.com/github/spec-kit.git@<tag> specify init . --ai claude`), not a skill: writes `/speckit.*` commands and a project "constitution". A whole workflow: choose it *instead of* kickoff. Pin a release tag. |
| poteto-mode | backnotprop/pstack | Lauren Tan's full routed workflow | slash. **Needs `/setup-pstack`, which writes `~/.claude/rules/pstack-models.md` (global).** Ships its own `tdd`, which clashes by name with the global one. |
| gstack (Core-10) | garrytan/gstack | You want Garry Tan's full sprint (office-hours → autoplan → review → qa → ship) instead of kickoff, code-review, playwright-cli and iterate-pr | **Global only; individual skills don't work without the full install (Bun, compiled binaries). Adds a global destructive-command guard and Stop hook to `~/.claude/settings.json` for every project. Update check on skill start. `/setup-browser-cookies` reads browser cookies via the macOS Keychain. `/gstack-ship` bumps VERSION/CHANGELOG, pushes and opens PRs. Codex review sends code to OpenAI if Codex is signed in.** By its own published evals: the review panel caught 78.9% vs 42.2% of planted bugs at 2.4× cost, the guard caught 98.1% of destructive commands; installed-but-idle showed no gain, and the full ship workflow matched a plain run at 7 to 11× the cost. Don't add its "never use other browser tools" CLAUDE.md line. See `research/7-gstack.md` for the install command. |
| Superpowers (whole pack) | obra/superpowers | You want its full workflow | `/plugin install superpowers@claude-plugins-official`. Adds a session-start hook. Brings a second `systematic-debugging` and a strict `test-driven-development`. |
| Matt Pocock's skills (whole pack) | mattpocock/skills | You want his full workflow | `/plugin install mattpocock-skills@claude-plugins-official`, then `/setup-matt-pocock-skills` per repo. Includes `grilling`. |

---

## Pick one per job

- **Project start:** `kickoff`, Addy Osmani's `spec-driven-development`, or GitHub Spec Kit: one.
- **Interview:** `kickoff`, not `grill-me`/`grilling` or gstack `/office-hours`. `grilling` auto-triggers on any "grill" phrase, so skills that need it (`grill-with-docs`, `improve-codebase-architecture`) compete with kickoff. Install it with `--rename mp-grilling` if you need them.
- **TDD:** the global `tdd`, not superpowers `test-driven-development` or pstack's `tdd`.
- **Debugging:** the global `systematic-debugging`; `diagnosing-bugs` only if you remove it globally.
- **CLAUDE.md upkeep:** the global `claude-md-improver`; `agents-md` for a one-time rewrite in multi-agent repos.
- **Design base:** `frontend-design` or `impeccable`; Taste Skill only for marketing pages, and not alongside Impeccable.
- **Feature flags:** vercel-flags or LaunchDarkly: whichever the project already uses.
- **Browser driver:** `playwright-cli`, agent-browser, chrome-devtools MCP, or gstack `/browse`: one.
- **Review:** `code-review` or gstack `/review`. **PRs:** `iterate-pr` or gstack `/gstack-ship`.

## Watchlist

**Only when the product itself is a knowledge graph or RDF/OWL data:** fabio-rovai `open-ontologies` (generate, validate and query ontologies with SHACL; needs its own MCP server built with `cargo install`) and Neo4j's ontology-builder skill approach. Not yet read at a pinned commit, so vet before installing. Not for ordinary apps: a project's domain model belongs in `GLOSSARY.md` (`domain-modeling`), and kickoff runs a deeper domain pass for specialized domains. **Skip "ontology" memory skills** (typed entity graphs triggered by "remember"): they duplicate Claude Code's built-in memory and GroundWork's learner, and bundle scripts.

Re-check every few months: getsentry `review-loop` (best multi-agent review loop, too new), AccessLint (most rigorous a11y, low adoption), oaustegard `featuring` (only real feature-mapping skill, built for Claude.ai), `planning-with-files` (popular, very heavy hooks), Vercel `agent-browser` + `dogfood` (can't be audited at install), Paul Hudson `swift-testing-pro` / `swiftdata-pro`, Storybook `stories`, ponytail, michael-denyer/pstack-claude (unvetted pstack port), PactFlow drift-testing (best contract-test loop, low adoption, installs Prism globally), Trail of Bits mutation-testing, Grafana k6-perf-test-website.
