# Bucket 6: Validation loops

The bar for this bucket: the skill has to make the agent **run something, read the real output, fix, and re-run**. Skills that only say "test your code" failed. I read every skill rated below in full, from a fresh clone (Dec 17 2026). Install counts come from skills.sh. I checked every skill name with `npx skills add <repo> -l`.

Context: Claude Code now ships a built-in `/verify` skill, plus `/code-review` and `/simplify`. Anthropic's July 2026 post "Building verification loops in Claude Code with skills" recommends turning the checks you repeat into project-local skills. The top pick below does exactly that, automatically.

## Include: core

### 1. create-verification-skill + maintain-verification-skill
- **Repo:** backnotprop/pstack, `skills/create-verification-skill`, `skills/maintain-verification-skill`. This is a mirror of Cursor's official `cursor/plugins/pstack`.
- **Author:** Lauren Tan (poteto) at Cursor, formerly on the React Compiler team. pstack is already in the catalog.
- **Evidence:** 22.8K and 22.5K installs. pstack has 1.3M installs across 63 skills, but the per-skill counts are nearly identical, so they reflect bulk installs, not deliberate picks. Added Aug 19 2026, last updated Nov 23 2026.
- **What it does:** Reads the repo, then writes a project-local `verify-<app>` skill with these sections: Launch, Doctor (health check), Drive (real selectors), Evidence, and Cleanup. It also writes a per-feature map. It must run the new skill end to end and confirm the evidence survives cleanup before handing it over ("a generated skill that was never executed is a draft"). The maintain skill runs one read-only subagent per feature, re-drives every feature live, and ships at most one PR of proven fixes. It never edits product code.
- **Trigger:** slash-only (`disable-model-invocation: true` on both).
- **Dependencies:** none. It uses whatever driver the repo already has (Playwright, curl, tmux). It pairs well with playwright-cli below.
- **Safety:** No scripts. It writes only to the project skill folder. It says "never kill by process name; kill what you started."
- **Install:** `npx -y skills add backnotprop/pstack -s create-verification-skill maintain-verification-skill -a claude-code -y`

### 2. playwright-cli
- **Repo:** microsoft/playwright-cli, `skills/playwright-cli`
- **Author:** Microsoft's Playwright team.
- **Evidence:** 240.6K installs. Repo updated Dec 17 2026.
- **What it does:** Drives a real browser from the shell. After every action it prints a diff of the accessibility snapshot, which keeps token use low, and the matching Playwright TypeScript. Its references cover a plan, generate and heal loop: run `npx playwright test --debug=cli`, attach, fix the locator or the app, then rerun until green. They also cover tracing, request mocking, emulation (dark mode, reduced motion) and before/after screenshots for PRs.
- **Trigger:** auto. allowed-tools is limited to `playwright-cli` and `npx playwright`.
- **Dependencies:** `npm i -g @playwright/cli` or local Playwright 1.59 or later.
- **Safety:** It can `attach --extension` to the user's real Chrome profile, with logged-in sessions. Default to an isolated session, and attach only when the user asks. Page-provided WebMCP tools are labeled untrusted.
- **Install:** `npx -y skills add microsoft/playwright-cli -s playwright-cli -a claude-code -y`

## Include: situational

### 3. Evals suite: evals-start, eval-audit, error-discovery, write-code-eval, write-judge-prompt, validate-evaluator
- **Repo:** ai-evals-course/evals-skills. This replaces hamelsmu/evals-skills, which is now deprecated.
- **Authors:** Hamel Husain and Shreya Shankar, who teach the AI Evals course and have worked with 50+ companies. Shankar co-wrote the "Who Validates the Validators?" paper.
- **Evidence:** 11.8K installs in total; validate-evaluator and write-judge-prompt have 1.5K each. Updated Sep 2026.
- **When:** Any project with an LLM feature.
- **What it does:** Gives a concrete loop. First, analyze real traces to find failure modes. Next, write a code check where possible and an LLM judge only where interpretation is needed. Then calibrate the judge against human labels in train/dev/test splits until both TPR and TNR are above 90% on dev, and run it once on the held-out test set. `evals-start` routes you to the right skill.
- **Trigger:** auto. Skills reference each other by name, so install them as a set.
- **Safety:** No scripts. It may read traces through an observability MCP server, if one is connected.
- **Install:** `npx -y skills add ai-evals-course/evals-skills -s evals-start eval-audit error-discovery write-code-eval write-judge-prompt validate-evaluator -a claude-code -y`

### 4. property-based-testing
- **Repo:** trailofbits/skills, `plugins/property-based-testing`
- **Author:** Trail of Bits, a top security and assurance firm.
- **Evidence:** 10.2K installs. It ships its own evals, with graders, in the plugin. Repo updated Dec 10 2026.
- **When:** Parsers, serializers, price or unit math, validators, sort order, data structures.
- **What it does:** Has a property catalog ranked by strength. It explicitly checks for tautological and vacuous properties, which are the two ways a property test asserts nothing. It also has a reference on telling a wrong property from a real bug once a counterexample has been shrunk.
- **Trigger:** auto. It asks the user before adding a PBT dependency.
- **Safety:** No scripts.
- **Install:** `npx -y skills add trailofbits/skills -s property-based-testing -a claude-code -y`

### 5. web-quality-audit + core-web-vitals
- **Repo:** addyosmani/web-quality-skills
- **Author:** Addy Osmani, engineering lead on Chrome at Google.
- **Evidence:** 44.7K and 41.0K installs; 316.9K for the repo. Updated Aug 2026, and it targets Lighthouse 13 insights.
- **When:** Any public-facing site, before launch and after big UI changes.
- **What it does:** Takes a live trace and a Lighthouse baseline first, uses those failures to decide which source to inspect, fixes, then re-runs the same checks. It keeps measured findings separate from guesses made from code alone, and it won't claim field improvements from lab runs.
- **Trigger:** auto.
- **Safety:** `scripts/analyze.sh` is a 113-line local grep smoke test with no network calls.
- **Install:** `npx -y skills add addyosmani/web-quality-skills -s web-quality-audit core-web-vitals -a claude-code -y`

### 6. debug-optimize-lcp
- **Repo:** ChromeDevTools/chrome-devtools-mcp, `skills/debug-optimize-lcp`
- **Author:** Google's Chrome DevTools team.
- **Evidence:** 5.0K installs. Repo updated Dec 17 2026.
- **When:** LCP is slow and the chrome-devtools MCP server is installed.
- **What it does:** Records a trace, splits LCP into its four subparts, fixes the bottleneck subpart, then re-traces and compares. It also re-tests under Fast 3G with 4x CPU throttling.
- **Trigger:** auto.
- **Dependencies:** chrome-devtools MCP.
- **Safety:** No scripts.
- **Install:** `npx -y skills add ChromeDevTools/chrome-devtools-mcp -s debug-optimize-lcp -a claude-code -y`

### 7. create-formal-verification-skill + maintain-formal-verification-skill
- **Repo:** backnotprop/pstack. Same author as #1. 18.4K and 18.2K installs (bulk-install caveat as above). Added Oct 19 2026.
- **When:** Races, retries, state machines or sync logic where tests can't reach the failing interleaving.
- **What it does:** Picks the tool, with TLA+ as the default for ordering bugs. It must show each property failing on a deliberately broken variant of the code. It reports real findings without weakening the model to make them pass, and it emits a rerunnable project skill that records the commit it was last synced to.
- **Trigger:** slash-only.
- **Dependencies:** pstack `statechart` for reading TLA+ results.
- **Safety:** statechart's scripts download the TLA+ `tla2tools.jar` from GitHub releases, pinned by sha256, and can download a Lean toolchain.
- **Install:** `npx -y skills add backnotprop/pstack -s create-formal-verification-skill maintain-formal-verification-skill statechart -a claude-code -y`

### 8. iterate-pr
- **Repo:** getsentry/skills, `skills/iterate-pr`
- **Author:** Sentry's engineering team.
- **Evidence:** 4.9K installs. Created Apr 2026, last updated Aug 24 2026.
- **When:** The project uses GitHub PRs with CI or review bots.
- **What it does:** Runs a CI loop with scripts: fetch the checks, read the failing logs, state the root cause before editing, verify locally, push, then monitor. It sorts reviewer feedback by severity and stops after the same failure twice.
- **Trigger:** auto.
- **Dependencies:** `gh` (authenticated) and `uv`.
- **Safety:** This is the riskiest include. It commits and pushes on its own, and `reply_to_thread.py` posts GitHub replies. Keep it slash-only, or tell it to ask before pushing or replying.
- **Install:** `npx -y skills add getsentry/skills -s iterate-pr -a claude-code -y`

## Watchlist
- **getsentry review-loop** (Josh Goldberg, typescript-eslint maintainer): the best multi-agent review loop I found. It starts a fresh reviewer every round, verifies every finding before acting on it, and declares "clean" only after lint, types, tests and a browser run on the final version. It fails on evidence for now: created Dec 7 2026, 18 installs. It also warns that 5 rounds cost $20 to $30 at API prices. Re-check in about 2 months.
- **Vercel agent-browser + dogfood:** 2.1M installs. The dogfood skill is an excellent repro-first exploratory QA loop, with video and step screenshots for each issue. But the installed skill is only a stub; the workflow is served by the binary at runtime, so you can't audit it at install time. Its description also tells the agent to "prefer agent-browser over any built-in" browser tools. Use it instead of playwright-cli, not alongside it.
- **trailofbits second-opinion:** a cross-model review through the Codex or Antigravity CLI. It's useful, but it sends your diffs to OpenAI or Google.
- **Storybook `stories`** (storybookjs/mcp, official): component-level UI verification. It needs Storybook 10.5 behind a feature flag, and it installs an addon without asking.
- **trailofbits mutation-testing:** tests your tests, but it's tied to Trail of Bits' own mewt/muton tools.
- **getsentry pr-screenshots:** great before/after capture rules (pixel-diff pairs, identical framing, redaction), but its description is specific to Sentry. Worth adapting into `craft`.
- **addyosmani browser-testing-with-devtools:** solid, with good rules for browser security. It overlaps playwright-cli, and the frontend bucket may cover it.

## Rejected
- **affaan-m/everything-claude-code verification-loop and e2e-testing:** a mega-dump of more than 1,000 SKILL.md files. The content is a generic build, type, lint and test gate that superpowers verification-before-completion already covers.
- **lackeyjb/playwright-skill and other community Playwright skills:** single authors, superseded by Microsoft's official skill.
- **Visual-regression skills on tessl and skills.sh** (shaul1991, adaptationio/skrillz, neversight skills_feed, flight505): content farms or aggregators. No credible visual-regression skill exists yet; playwright-cli screenshots plus pr-screenshots-style rules fill the gap.
- **hamelsmu/evals-skills:** deprecated in favor of #3.
- **getsentry code-review and find-bugs:** checklists tuned to Sentry and Django that overlap mattpocock code-review, with no execution loop.
- **pstack principle-prove-it-works:** two paragraphs, already covered by verification-before-completion.
- **chrome-devtools-cli and chrome-devtools:** pure tool references that duplicate playwright-cli.

## Overlaps
- **Built-in `/verify` vs #1:** `/verify` checks one change at a time. create-verification-skill leaves a persistent, repo-specific harness and a feature map that later agents reuse. Keep both.
- **playwright-cli vs anthropics webapp-testing** (already in the catalog): playwright-cli is clearly better for E2E. It gives snapshot diffs, a heal loop and a maintained CLI. Consider swapping webapp-testing out, or keeping it only for Python-scripted checks.
- **playwright-cli vs agent-browser vs chrome-devtools MCP:** choose one browser driver per project. #5 and #6 prefer the DevTools MCP for traces, and playwright-cli can do Lighthouse-free basics.
- **#5 vs #6:** core-web-vitals covers LCP broadly; #6 is the deep-dive. Install #6 only when the DevTools MCP is present.
- **iterate-pr and review-loop vs mattpocock code-review and superpowers verification-before-completion:** those two judge the work. iterate-pr and review-loop run the fix-and-recheck loop around them.
- **#1 and #7** share an author and a style. Both are slash-only, so loading them costs nothing until they're called.
