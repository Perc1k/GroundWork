# Skill catalog

Every skill here was read in full and held to the bar in `research/RUBRIC.md`: proven author, real evidence, specific instructions, safe, maintained, and adds something new. Most candidates failed. The full reports, with evidence, rejected candidates and reasons, live in `research/` at the GroundWork repo root (December 2026).

**Install pattern** (project scope): `npx -y skills add <source> -s <skill> -p -a claude-code -y`

**Trigger:** *auto* means the agent loads it when relevant. *slash* means it only runs when the user types it, so the project `CLAUDE.md` must say when to type it.

**Evidence caveat:** skills.sh install counts inside one repo are often near-identical (pstack, addyosmani, prisma). That signals whole-repo bulk installs, so treat counts as repo popularity, not per-skill proof.

---

## 0. Global core

Installed for every project by `bootstrap.sh --core`. Don't reinstall per project.

| Skill | Source | Job | Trigger |
|---|---|---|---|
| kickoff, retrofit, shop, craft | GroundWork | Start or retrofit projects, pick skills, quality bar | auto |
| tdd + codebase-design | mattpocock/skills | Test-first vertical slices behind deep, small interfaces. `tdd` needs `codebase-design`. | auto |
| domain-modeling | mattpocock/skills | Keeps `GLOSSARY.md` and `docs/adr/` current as decisions settle | auto |
| systematic-debugging | obra/superpowers | Root cause before fixes. Ships `find-polluter.sh`, which only runs the project's own tests. | auto |
| verification-before-completion | obra/superpowers | No "done" without running the proof | auto |
| claude-md-improver | anthropics/claude-plugins-official | Scores and patches CLAUDE.md, edits only after approval | auto |
| frontend-design | anthropics/skills | Distinctive visual direction, no templated AI look | auto |
| web-design-guidelines | vercel-labs/agent-skills | ~190 testable UI rules, `file:line` findings, no network | auto |
| emil-design-eng | emilkowalski/skills | Motion and interaction craft from Emil Kowalski (long: 678 lines) | auto |
| reframe, sharpen, unslop | backnotprop/pstack | Expert vocabulary, deeper asks, de-slopped prose | slash |
| create-verification-skill, maintain-verification-skill | backnotprop/pstack | Writes and maintains a project-specific `verify-<app>` skill plus a feature map, run end to end before handoff | slash |
| ast-grep-outline | ast-grep/agent-skill | Outline code before reading it (2 to 9% of file size in a spot check). Installed only if the `ast-grep` CLI exists. | auto |

**Optional swap (`bootstrap.sh --impeccable`):** `impeccable` (pbakaus/impeccable) replaces `frontend-design`. It's the stronger design tool: 24 sub-commands, a hard craft floor (contrast, measure, required states), a 63-rule slop detector, and DESIGN.md generation. **Flag:** its launcher downloads a checksum-verified engine binary into a home-folder cache, and skills.sh shows Snyk Fail and Socket Warn for it. Never install both.

---

## 1. Code craft, by stack

Pick by the project's language. These give `craft` concrete per-stack rules.

| Stack | Skill | Source | Use when | Notes |
|---|---|---|---|---|
| React | vercel-react-best-practices | vercel-labs/agent-skills | Any React app | 70 impact-ranked performance rules, React 19 |
| React | vercel-composition-patterns | vercel-labs/agent-skills | Component APIs, design systems | Compound components, no boolean-prop sprawl |
| Next.js | *(no skill)* | Next.js | Any Next app | Next retired its skill. On 16.3+ `next dev` writes version-matched agent docs; older: `npx @next/codemod@canary agents-md` (ask first). |
| Next.js | next-cache-components-optimizer | vercel/next.js | 16.3+ with Cache Components and slow routes | Failing e2e test first, then fix. Needs `@next/playwright`. |
| Node | node | mcollina/skills | Node backends, CLIs | Matteo Collina (Node TSC, Fastify). Benchmarks each fix. |
| TypeScript | typescript-magician | mcollina/skills | Type errors, removing `any`, hard generics | `tsc --noEmit` before and after. Can be wordy. |
| Swift | swiftui-pro | twostraws/SwiftUI-Agent-Skill | Any SwiftUI app | Paul Hudson. iOS 27 / Swift 6.4, checks deployment target. |
| Swift | swift-concurrency-pro | twostraws/Swift-Concurrency-Agent-Skill | async/await, actors, Swift 6 errors | Forbids `@unchecked Sendable` as a silencer |
| Python | uv, ruff, ty | astral-sh/agent-plugins | Any Python | Official Astral. Restraint rules: don't reformat untouched code. |
| Python | modern-python | trailofbits/skills | New Python projects only | Adds detect-secrets, pip-audit, zizmor. Asks before using its template. |
| Rust | rust-best-practices | apollographql/skills | Rust projects | Ends with `cargo clippy ... -D warnings` |

No Go skill cleared the bar.

---

## 2. Architecture and backend

Architecture and ADRs are covered by `codebase-design` and `domain-modeling` (global) plus `improve-codebase-architecture` below. Don't add a second ADR skill.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| api-and-interface-design | addyosmani/agent-skills | Any project with an API or public module | Best idempotency guidance found; 12-item checklist |
| security-and-hardening | addyosmani/agent-skills | Anything with users, auth, uploads or payments | STRIDE first; Ask-First tier adds confirmations |
| security-review | getsentry/skills | Before merging auth, input, file, SSRF or payment changes | High-confidence findings only; prefer over the built-in `/security-review` |
| observability-and-instrumentation | addyosmani/agent-skills | A service, job or integration going to production | Skip for prototypes |
| supabase-postgres-best-practices | supabase/agent-skills | Any Postgres (any host) | Strongest evidence in bucket: tessl 95% eval impact |
| supabase | supabase/agent-skills | Supabase projects | Fetches Supabase docs and changelog |
| prisma-orm-setup + prisma-client-api | prisma/skills | Prisma projects | Version-aware for Prisma 7/8 |
| workers-best-practices (+ durable-objects) | cloudflare/skills | Cloudflare Workers / DO / Queues | Fetches Cloudflare docs |
| stripe-best-practices | stripe/ai | Payments, subscriptions | **Can suggest creating a Stripe sandbox account with an email: always ask first.** Mild vendor upsell. |
| better-auth-best-practices (+ better-auth-security-best-practices) | better-auth/skills | Better Auth | Runs `npx auth@latest`: pin the version |
| improve-codebase-architecture | mattpocock/skills | An existing codebase feels tangled | slash |

No Drizzle skill exists from the Drizzle team.

---

## 3. Mapping and context

| Skill | Source | Use when | Flags |
|---|---|---|---|
| agents-md | getsentry/skills | Repo shared with Codex, Cursor or Copilot, or a bloated CLAUDE.md needing a rewrite | Makes CLAUDE.md a symlink to AGENTS.md and adds a commit-attribution section: drop either if unwanted. Use instead of claude-md-improver, not with it. |
| documentation-and-adrs | addyosmani/agent-skills | Older repo with docs of unknown freshness | Use only its git-based doc-drift check; let domain-modeling own ADRs |
| repomix-explorer | yamadashy/repomix | Mapping someone else's repo (a dependency or reference) | Runs unpinned `npx repomix@latest`; write output to /tmp |
| handoff | mattpocock/skills | Long sessions you want to continue fresh | slash |
| grill-with-docs | mattpocock/skills | Big projects wanting glossary and ADRs from the interview | slash. **Needs `grilling` and `domain-modeling` installed too.** |

**For "where does X live", use Claude Code's LSP plugins, not a skill.** `typescript-lsp`, `pyright-lsp`, `gopls-lsp`, `rust-analyzer-lsp` (and others) from claude-plugins-official give go-to-definition and find-references. Each needs its language server installed globally (for example `npm i -g typescript-language-server typescript`). Recommend by stack.

No feature-mapping skill cleared the bar. `create-verification-skill` (global) writes a per-feature map as part of its harness, which is the best option today.

---

## 4. Token efficiency

The research finding: most token-saving tools don't save money in paired tests. Cost is mostly the conversation re-read each turn, so what works is **fewer turns, a smaller always-loaded context, and less reading.** Those habits live in `CLAUDE.global.md`, not in skills.

| Tool | Source | Use when | Notes |
|---|---|---|---|
| Lean mode | JetBrains/benjamin-plus-skill (vendored in `hooks/`) | You want lower cost on every session | Set `LEAN_MODE="on"` in `config.sh`. Measured −17.9% median cost, −22% tokens, quality unchanged (80 paired tasks, Sonnet at low effort; a later run found −10%). Only works as a hook, not as a skill. **Tension:** it says not to build checks the task didn't ask for; an explicit test request or `tdd` wins. |
| ast-grep | ast-grep/agent-skill | Large codebases, codemods, "find every X without Y" | Needs the `ast-grep` CLI. Tests each rule before running it. |
| session-report | anthropics/claude-plugins-official | A project's bill feels high after a few weeks | Reads `~/.claude/projects` (read-only). Try the built-in `/usage` first. |

Rejected after measurement: caveman, rtk, context-mode, claude-mem. See `research/4-token-efficiency.md`.

---

## 5. Design systems and frontend

The global design trio (`frontend-design` or `impeccable`, `web-design-guidelines`, `emil-design-eng`) covers most UI work. Standardize on **one `DESIGN.md` at the repo root**. Impeccable, shadcn and Emil's skills all read or write it.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| shadcn | shadcn/ui | Project has `components.json` or adopts shadcn/ui | **Runs `npx shadcn@latest info` on every load and pre-approves unpinned `npx shadcn@latest`** (Socket Fail). Asks before registry changes. |
| figma-design-to-code | figma/mcp-server-guide | Designs live in Figma and the Figma MCP is connected | Skip if the Figma plugin already serves its own skills. Lower Figma seats are capped at 6 tool calls a month. |
| figma-generate-library (+ figma-use) | figma/mcp-server-guide | Building or syncing a design system in Figma from code | Writes to the Figma canvas |
| vercel-composition-patterns | vercel-labs/agent-skills | Designing component APIs | (also in section 1) |
| accessibility | addyosmani/web-quality-skills | Public sites, WCAG matters | Audit, fix, re-audit loop through Chrome DevTools MCP |
| review-animations | emilkowalski/skills | Before shipping motion-heavy UI | slash. Strict reviewer. |
| break-ui | emilkowalski/skills | A screen has only been seen with demo data | Reports breaks first, changes nothing until asked |
| mobile-native | emilkowalski/skills | PWAs, mobile-first web | Never disables zoom |

**Overlap rules:** On motion, Emil's skills win. On visual direction, Impeccable or frontend-design wins. web-design-guidelines (static), Addy's accessibility (rendered page) and Impeccable's audit work at different levels and can coexist. Emil's `prototype` has the same name as mattpocock's `prototype`, so never install both.

No official Tailwind Labs or Motion skill exists. Community ones are documentation dumps.

---

## 6. Validation loops

Global already has `verification-before-completion` and the pstack verification pair. Claude Code also ships built-in `/verify`, `/code-review` and `/simplify`.

| Skill | Source | Use when | Flags |
|---|---|---|---|
| playwright-cli | microsoft/playwright-cli | Any web UI: E2E, plan/generate/heal loop, screenshots | Needs `@playwright/cli`. Use an isolated browser session; only attach to the user's real Chrome when asked. **Replaces anthropics `webapp-testing`.** Pick one browser driver per project. |
| evals suite (evals-start, eval-audit, error-discovery, write-code-eval, write-judge-prompt, validate-evaluator) | ai-evals-course/evals-skills | Any LLM feature | Hamel Husain and Shreya Shankar. Install as a set. |
| property-based-testing | trailofbits/skills | Parsers, pricing or unit math, validators, data structures | Asks before adding a dependency |
| web-quality-audit + core-web-vitals | addyosmani/web-quality-skills | Public sites, before launch | Measures first, fixes, re-measures |
| debug-optimize-lcp | ChromeDevTools/chrome-devtools-mcp | Slow LCP with the DevTools MCP installed | Re-tests under throttling |
| create-formal-verification-skill + maintain-formal-verification-skill (+ statechart) | backnotprop/pstack | Races, retries, state machines, sync logic | slash. Downloads TLA+ tools pinned by sha256. |
| iterate-pr | getsentry/skills | GitHub PRs with CI or review bots | **Commits, pushes and posts GitHub replies on its own.** Tell it to ask before pushing or replying. |
| code-review | mattpocock/skills | Structured diff review before merging | |
| diagnosing-bugs | mattpocock/skills | Hard bugs, perf regressions | Alternative to systematic-debugging: pick one |

No credible visual-regression skill exists yet. Use playwright-cli screenshots.

---

## 7. Workflow packs and other picks

| Skill | Source | Use when |
|---|---|---|
| prototype | mattpocock/skills | Answering a design question with a throwaway build |
| writing-plans, subagent-driven-development, using-git-worktrees | obra/superpowers | Multi-day features, parallel agents |
| poteto-mode | cursor/plugins pstack | Lauren Tan's full routed workflow, for serious builds (slash) |

Whole packs (only if you want their full workflow; they overlap the core): Superpowers `/plugin install superpowers@claude-plugins-official` (adds a session-start hook); Matt Pocock `/plugin install mattpocock-skills@claude-plugins-official`; pstack port `/plugin marketplace add michael-denyer/pstack-claude`.

## Pick one per job

- TDD: `tdd` (global), not superpowers `test-driven-development`.
- Interview: `kickoff`, not `grill-me`.
- Debugging: `systematic-debugging` (global) or `diagnosing-bugs`.
- CLAUDE.md upkeep: `claude-md-improver` (global) or `agents-md`.
- Design base: `frontend-design` or `impeccable`.
- Browser driver: `playwright-cli`, agent-browser, or chrome-devtools MCP: one.

## Watchlist (re-check every few months)

getsentry `review-loop` (best multi-agent review loop, too new), AccessLint (most rigorous a11y, low adoption), oaustegard `featuring` (only real feature-mapping skill, built for Claude.ai), `planning-with-files` (popular, very heavy hooks), Vercel `agent-browser` + `dogfood` (can't be audited at install), Paul Hudson `swift-testing-pro` / `swiftdata-pro`, Storybook `stories`, ponytail.
