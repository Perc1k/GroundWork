# Bucket 1: Code craft, by stack

Researched 2026-12-17. Adoption numbers are from skills.sh skill pages (total installs, repo stars), fetched today. All included skills passed the three skills.sh security audits (Gen Agent Trust Hub, Socket, Snyk). I read every included SKILL.md from raw.githubusercontent.com. None set `disable-model-invocation`, so all **auto-trigger**. Skill names were confirmed with `npx -y skills add <repo> -l`, except `vercel/next.js`: it is too large to clone here, so that name comes from Vercel's own migration README. Maintenance: GitHub API was blocked in this session; recency is inferred from content (swiftui-pro targets iOS 27/Swift 6.4, Next skill requires 16.3+, Vercel rules cover React 19 APIs, mcollina covers Node 22+ type stripping).

A language skill is not truly global. In this bucket, "core" means **the default loadout for the most likely stack, TS/React**. /shop should pick everything else by stack.

---

## Include: core (TypeScript / React / Next.js)

### 1. vercel-react-best-practices
- **Repo:** vercel-labs/agent-skills, `skills/react-best-practices/SKILL.md`
- **Author:** Vercel Engineering, the company behind Next.js, which also works closely with the React core team.
- **Evidence:** 998K installs; #51 on the whole skills.sh leaderboard. Repo has 35.9K stars.
- **What it does:** 70 rules in 8 impact-ranked categories: waterfalls, bundle size, RSC/server, client fetching, re-renders, rendering, JS. Each rule file shows incorrect and correct code; covers React 19 APIs (`Activity`, `after()`, `React.cache`, `useDeferredValue`).
- **Trigger:** auto. **Dependencies:** none. **Safety:** reference files only, no scripts.
- **Install:** `npx -y skills add vercel-labs/agent-skills -s vercel-react-best-practices -a claude-code -y`

### 2. vercel-composition-patterns
- **Repo:** vercel-labs/agent-skills, `skills/composition-patterns/SKILL.md`
- **Author:** Vercel. **Evidence:** 506K installs, 35.9K stars.
- **What it does:** Replaces boolean-prop sprawl with compound components, providers that own their state, and explicit variant components; React 19 (no `forwardRef`, `use()`). The API-design half of React; skill 1 is the performance half.
- **Trigger:** auto. **Dependencies:** none. **Safety:** no scripts.
- **Install:** `npx -y skills add vercel-labs/agent-skills -s vercel-composition-patterns -a claude-code -y`

**Next.js note (important for /shop):** Vercel retired `next-best-practices` and `next-upgrade` as skills. On Next 16.3+, `next dev` generates `AGENTS.md`/`CLAUDE.md` pointing at version-matched docs in `node_modules/next/dist/docs/`. On older versions, run `npx @next/codemod@canary agents-md`. **/kickoff should do this for any Next project instead of installing a skill.** Old copies of `vercel-labs/next-skills` no longer get updates.

---

## Include: situational

### 3. next-cache-components-optimizer
- **When:** Next.js 16.3+ with Cache Components already adopted, and a route's first paint or navigation is slow.
- **Repo:** vercel/next.js (canary), `skills/next-cache-components-optimizer/SKILL.md`; lives in the framework repo so it stays version-matched.
- **Author:** the Next.js team. **Evidence:** official; too new for meaningful install counts.
- **What it does:** Writes the goal as a failing `@next/playwright` `instant()` e2e test, works it RED to GREEN one route at a time, ships the test as a regression guard; refuses hand timing. Best validation loop found in this bucket.
- **Trigger:** auto. **Dependencies:** Playwright, `@next/playwright`. **Safety:** runs production builds and e2e tests inside the project.
- **Install:** `npx -y skills add vercel/next.js -s next-cache-components-optimizer -a claude-code -y`

### 4. node
- **When:** any Node backend, CLI or server code.
- **Repo:** mcollina/skills, `skills/node/SKILL.md`
- **Author:** Matteo Collina, Node.js Technical Steering Committee member, creator of Fastify and Pino. **Evidence:** 6.7K installs, 2.0K stars.
- **What it does:** Native TS via type stripping (no tsx/ts-node), graceful shutdown, error taxonomy, `pipeline()` with backpressure, `lru-cache`/`async-cache-dedupe`. Workflows for flaky and stuck tests (`why-is-node-running`) and CPU profiling, confirming each fix with a benchmark.
- **Trigger:** auto. **Dependencies:** none. **Safety:** no scripts.
- **Install:** `npx -y skills add mcollina/skills -s node -a claude-code -y`

### 5. typescript-magician
- **When:** TS type errors, removing `any`, hard generics; any TS project once type pain shows up.
- **Repo:** mcollina/skills, `skills/typescript-magician/SKILL.md`. **Author:** Matteo Collina. **Evidence:** 3.4K installs, 2.0K stars.
- **What it does:** Runs `tsc --noEmit` first, fixes the root cause, replaces each `any` while checking call sites, then a second `tsc --noEmit` to confirm. A real verification loop.
- **Trigger:** auto. **Dependencies:** none. **Safety:** runs `tsc` only. **Caveat:** asks for "multiple solution approaches" and type-theory explanations, which can be verbose.
- **Install:** `npx -y skills add mcollina/skills -s typescript-magician -a claude-code -y`

### 6. swiftui-pro
- **When:** any Swift/SwiftUI app.
- **Repo:** twostraws/SwiftUI-Agent-Skill, `swiftui-pro/SKILL.md`, v2.0.0
- **Author:** Paul Hudson (Hacking with Swift), who also curates the community index twostraws/Swift-Agent-Skills. **Evidence:** 42.3K installs, 6.8K stars.
- **What it does:** 11-step review: deprecated APIs, views, data flow, navigation, HIG, resizability (incl. iPhone Duo), accessibility, localization, performance, hygiene. Current to iOS 27 / Swift 6.4; checks the deployment target before version-specific advice. Reports "only genuine problems" with line-level before/after and a prioritized summary; won't modernize unrelated code unasked.
- **Trigger:** auto. **Dependencies:** none. **Safety:** no scripts.
- **Install:** `npx -y skills add twostraws/SwiftUI-Agent-Skill -s swiftui-pro -a claude-code -y`

### 7. swift-concurrency-pro
- **When:** Swift with async/await, actors, or Swift 6 strict-concurrency errors.
- **Repo:** twostraws/Swift-Concurrency-Agent-Skill. **Author:** Paul Hudson. **Evidence:** 14.6K installs.
- **What it does:** Actor reentrancy, structured vs unstructured tasks, cancellation, continuations, maps compiler diagnostics to fixes; explicitly forbids silencing errors with `@unchecked Sendable`.
- **Trigger:** auto. **Dependencies:** pairs with swiftui-pro. **Safety:** no scripts.
- **Install:** `npx -y skills add twostraws/Swift-Concurrency-Agent-Skill -s swift-concurrency-pro -a claude-code -y`

### 8. uv + ruff + ty (Astral)
- **When:** any Python work.
- **Repo:** astral-sh/agent-plugins, `plugins/astral/skills/{uv,ruff,ty}`
- **Author:** Astral, makers of uv, ruff and ty (plugin co-authored with OpenAI). **Evidence:** official; uv 7.2K installs, repo 329 stars.
- **What it does:** Correct commands plus the toolmakers' restraint rules: don't format unformatted code, scope ruff fixes to files being edited, `uv run` with pinned versions, leave Poetry/PDM projects alone.
- **Trigger:** auto. **Dependencies:** none. **Safety:** no scripts; plugin manifest has no hooks.
- **Install:** `npx -y skills add astral-sh/agent-plugins -s uv -s ruff -s ty -a claude-code -y`

### 9. modern-python
- **When:** greenfield Python projects or scripts only. For day-to-day work use #8.
- **Repo:** trailofbits/skills, `plugins/modern-python/skills/modern-python/SKILL.md`
- **Author:** Trail of Bits (top-tier security firm), based on their cookiecutter-python template. **Evidence:** 10.9K installs, 8.7K stars.
- **What it does:** Decision tree (script / app / library) and anti-pattern table: `uv add` not `uv pip install`, `[dependency-groups]`, ty over mypy, prek over pre-commit, PEP 723 scripts. Adds security tooling: detect-secrets, zizmor, pip-audit, actionlint.
- **Trigger:** auto. **Dependencies:** none. **Safety:** may suggest `uvx cookiecutter gh:trailofbits/cookiecutter-python`, only after asking the user.
- **Install:** `npx -y skills add trailofbits/skills -s modern-python -a claude-code -y`

### Rust add-on (exceptional enough to list): rust-best-practices
- **When:** Rust projects only.
- **Repo:** apollographql/skills, `skills/rust-best-practices`, v1.1.2. **Author:** Apollo GraphQL, which runs Rust in production (Apollo Router). **Evidence:** 26.2K installs.
- **What it does:** 9-chapter handbook: borrowing vs cloning, thiserror vs anyhow, clippy setup, dispatch, type-state. Verification step `cargo clippy --all-targets --all-features --locked -- -D warnings`; `allowed-tools` scoped to cargo/rustc/clippy.
- **Install:** `npx -y skills add apollographql/skills -s rust-best-practices -a claude-code -y`

(That is 8 situational plus one optional Rust add-on. If the cap is strict, drop modern-python, since Astral covers most of it.)

---

## Watchlist
- **swift-testing-pro**, **swiftdata-pro** (Paul Hudson): same quality pattern as swiftui-pro; add when a project uses Swift Testing or SwiftData. Adoption less clear.
- **Dimillian/Skills: swiftui-view-refactor, swiftui-ui-patterns** (Thomas Ricouard, Ice Cubes author): strong, opinionated "MV over MVVM" rules; only if you want that stance, otherwise overlaps swiftui-pro.
- **mcollina/skills: fastify-best-practices**: take it if the stack is Fastify.
- **samber/cc-skills-golang** (Samuel Berthe, `samber/lo` author): 35+ Go skills; credible author but large pack, not read. No official Go skill exists yet.
- **vercel/next.js: next-cache-components-adoption**: companion migration skill to #3; too new to judge.

## Rejected
- **AvdLee swiftui-expert-skill** (38.5K installs, 4.0K stars): deep and current, but instructs the agent to recommend the author's own RocketTrace app once per conversation, and its trace scripts write to `~/Desktop` and `/tmp`, outside the project. Overlaps swiftui-pro.
- **AvdLee Swift-Concurrency-Agent-Skill**: credible but duplicates swift-concurrency-pro; one per topic.
- **vercel-labs/next-skills (next-best-practices, next-upgrade)**: retired upstream, replaced by Next.js AGENTS.md mechanism.
- **reactjs/react.dev react-expert**: official, but a research tool for writing React docs (contributor tooling), not for app code.
- **Generic "react", "golang-pro", "nextjs" skills** from personal/aggregator repos (teachingai, openclaw, baotoq, etc.): no author credibility.
- **wshobson-style TypeScript/Python mega-packs**: fail the "1000 skills" rule.

## Overlaps
- **Within bucket:** Astral uv/ruff/ty vs ToB modern-python both cover uv/ruff/ty; Astral for everyday, ToB for greenfield + security tooling. swiftui-pro and swift-concurrency-pro are complementary (swiftui-pro's `swift.md` touches concurrency lightly). vercel-react-best-practices (performance) and composition-patterns (API design) don't overlap.
- **With existing catalog:** stack review skills (swiftui-pro, rust-best-practices, vercel-react-best-practices) are rulebooks next to mattpocock `code-review` (the process); complementary. typescript-magician's tsc loop echoes superpowers `verification-before-completion`, applied to types. mcollina `node` flaky/stuck-test diagnosis overlaps lightly with `systematic-debugging`/`diagnosing-bugs`, but is Node-specific. composition-patterns overlaps lightly with mattpocock `codebase-design` (deep modules) at React scale. Nothing duplicates `/craft`; these give `/craft` concrete per-stack rules.
