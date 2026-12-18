# Bucket 5: Design systems and frontend design

Researched 2026-12-17. Every skill rated below was read in full or in its key sections, from a fresh clone of its repo. Skill names were confirmed with `npx skills add <repo> -l`. Install counts come from skills.sh pages (retrieved Dec 16-18, 2026). I couldn't get star counts from the GitHub API in this session, so stars are from skills.sh or ecosyste.ms.

## Include: core (3)

### 1. impeccable
- **Repo:** pbakaus/impeccable, `.claude/skills/impeccable/` (v4.13.16, last commit Dec 18 2026)
- **Author:** Paul Bakaus, creator of jQuery UI and former Google Chrome/AMP DevRel lead. The skill started as an extension of Anthropic's frontend-design. Latent Space featured it, and he gave an AI Engineer World's Fair workshop on it.
- **Evidence:** 495.6K installs and 127.7K stars (skills.sh). ecosyste.ms counted 22.3K stars in April, so adoption is growing fast.
- **What it does:** One skill with 24 sub-commands:
  - `critique` gives a heuristic-scored UX review.
  - `audit` gives a11y, performance, theming and responsive findings ranked P0 to P3.
  - It also has `polish`, `typeset`, `layout`, `harden`, `quieter`/`bolder`, `document` (writes DESIGN.md) and `extract` (pulls repeated patterns into tokens and components).
  - Its `craft-floor.md` sets hard numeric checks: contrast at least 4.5:1, 65-75ch measure, tracking floor, required states, browser-surface theming. It also bans specific slop: eyebrow kickers, gradient text, side-bar cards, nested cards.
  - It checks the rendered page with screenshots, and a 63-rule deterministic slop detector can run as a hook.
- **Trigger:** Auto, and also `/impeccable <cmd>`. It sets `user-invocable: true` and does not disable model invocation.
- **Depends on:** Nothing required. It uses a browser MCP if one is present.
- **Safety:**
  - The `scripts/impeccable` launcher downloads a platform engine binary from GitHub releases and checks its SHA-256 against a bundled manifest (it refuses to run on a mismatch). It caches the binary outside the project, under a home-dir cache.
  - `live` mode injects an overlay into the local dev server. On Apply it runs the project's optional `impeccable:manual-edit-validate` npm script.
  - `pin` creates extra top-level skills such as `/audit`, which can cause name collisions.
  - skills.sh audits: Gen Agent Trust Hub Pass, Socket Warn, Snyk Fail. The Fail is most likely from the binary download. Review before adopting.
  - The automatic design hook comes only with `npx impeccable install`, not with the skills CLI.
- **Install:** `npx -y skills add pbakaus/impeccable -s impeccable -a claude-code -y`

### 2. web-design-guidelines (Vercel Web Interface Guidelines)
- **Repo:** vercel-labs/agent-skills, `skills/web-design-guidelines` (last commit Dec 11 2026)
- **Author:** Vercel's design engineering team. The guidelines are the public Web Interface Guidelines.
- **Evidence:** 992-995K installs, 36.0K stars. All three security audits passed (Gen, Socket, Snyk).
- **What it does:** Reviews UI files against about 190 lines of terse, testable rules. They cover a11y (labels, aria-live, skip links), focus states, forms (autocomplete, paste, inline errors), animation (reduced motion, no `transition: all`, interruptible), typography, images, performance, i18n and dark mode. Output is `file:line` findings.
- **Trigger:** Auto ("review my UI", "check accessibility").
- **Depends on:** None.
- **Safety:** The cleanest skill in this bucket. The rules are a SHA-pinned local snapshot, and the skill explicitly says "do not fetch rules from the network". No scripts.
- **Install:** `npx -y skills add vercel-labs/agent-skills -s web-design-guidelines -a claude-code -y`

### 3. emil-design-eng
- **Repo:** emilkowalski/skills, `skills/emil-design-eng` (last commit Dec 17 2026)
- **Author:** Emil Kowalski, design engineer formerly at Vercel and Linear. He created Sonner and Vaul and runs the animations.dev course. This is the most respected voice on UI motion craft.
- **Evidence:** 544.4K installs (skills.sh). Tessl quality score 82 and impact 99%, a 1.17x lift across 3 evals. Tessl's security finding: Low.
- **What it does:** An animation decision framework:
  - Frequency decides whether to animate at all (keyboard actions never animate).
  - Easing is chosen by enter/exit, and it supplies custom cubic-beziers.
  - It has duration tables, springs, origin-aware popovers, clip-path, gestures, Sonner-style component principles and stagger.
  - Reviews come back as a Before/After/Why table.
- **Trigger:** Auto.
- **Depends on:** None.
- **Safety:** Plain markdown, no scripts. It is long (678 lines), so it costs real context when it loads.
- **Install:** `npx -y skills add emilkowalski/skills -s emil-design-eng -a claude-code -y`

## Include: situational (8)

### shadcn (official)
- **Use when:** The project has a `components.json` file, or is starting on shadcn/ui.
- **Repo and evidence:** shadcn/ui `skills/shadcn`, committed Dec 17 2026. 191.4K installs.
- **What it does:** Injects live project context: base (radix, base, aria or ui-sdk), Tailwind v3 or v4, icon library, aliases. It enforces composition rules (FieldGroup/Field, `data-invalid`+`aria-invalid`, Dialog titles, semantic tokens, `gap-*` instead of `space-*`) and requires docs lookups through `npx shadcn docs`. It has a DESIGN.md-to-design-system workflow and ships 20 evals.
- **Trigger:** Auto only (`user-invocable: false`).
- **Safety:**
  - `!npx shadcn@latest info --json` runs on every load.
  - `allowed-tools` pre-approves `npx shadcn@latest *`, which is unpinned `@latest`.
  - skills.sh: Socket Fail, Snyk Warn, both for the shell directives.
  - It does tell the agent to ask before picking a registry or overwriting a preset.
- **Install:** `npx -y skills add shadcn/ui -s shadcn -a claude-code -y`

### figma-design-to-code (official Figma)
- **Use when:** Designs live in Figma and the Figma MCP is connected.
- **Repo and evidence:** figma/mcp-server-guide `skills/figma-design-to-code`, committed Dec 17 2026. 4.0K installs. The skill is new, but it comes from the vendor itself.
- **What it does:** Requires a screenshot as the visual target and forbids using the screenshot in code. It re-fetches sparse nodes, reuses Code Connect components and project tokens instead of raw markup, and verifies the geometry of every asset before it finishes.
- **Trigger:** Auto.
- **Safety:**
  - Needs the Figma MCP. Starter, View and Collab seats are limited to 6 tool calls a month.
  - It sends skill names as a logging parameter.
  - If the Figma plugin is already installed, the server serves these skills itself, so don't install them twice.
- **Install:** `npx -y skills add figma/mcp-server-guide -s figma-design-to-code -a claude-code -y`

### figma-generate-library (official Figma)
- **Use when:** You're building or reconciling a design system in Figma from code: variables, modes, variant sets, token bindings.
- **Evidence:** 5.4K installs.
- **What it does:** Locks scope first, with a strict definition of done and evidence-based validation. Must be loaded together with `figma-use`. If you're on an Org or Enterprise plan, pair it with `figma-code-connect`.
- **Trigger:** Auto.
- **Safety:** Writes to the Figma canvas. That's free during beta and will later be paid by usage.
- **Install:** `npx -y skills add figma/mcp-server-guide -s figma-generate-library -a claude-code -y`, then the same command with `-s figma-use`.

### vercel-composition-patterns
- **Use when:** You're designing component APIs for a design system or shared library.
- **Evidence:** 512.0K installs.
- **What it does:** 8 rules with incorrect/correct examples: no boolean-prop proliferation, compound components, explicit variant components, provider-owned state, React 19 without forwardRef.
- **Trigger:** Auto.
- **Safety:** Plain markdown, no scripts.
- **Install:** `npx -y skills add vercel-labs/agent-skills -s vercel-composition-patterns -a claude-code -y`

### accessibility (Addy Osmani)
- **Use when:** The site is public, or WCAG/508 conformance matters.
- **Repo and evidence:** addyosmani/web-quality-skills, committed Aug 2026. Addy Osmani is a Google Chrome engineering lead. 82.2K installs.
- **What it does:** An evidence-led loop. It runs Lighthouse through Chrome DevTools MCP, inspects the accessibility tree, tests by keyboard, fixes, then re-runs the audit. It says plainly that a score of 100 is not WCAG conformance. WCAG 2.2, 464 lines.
- **Trigger:** Auto.
- **Safety:** Plain markdown, no scripts.
- **Install:** `npx -y skills add addyosmani/web-quality-skills -s accessibility -a claude-code -y`

### review-animations (Emil)
- **Use when:** Before shipping any motion-heavy UI.
- **Evidence:** 389.4K installs.
- **What it does:** A strict reviewer ("approval is earned") with ten non-negotiable standards and a STANDARDS.md that supplies every value it recommends.
- **Trigger:** Slash-only (`disable-model-invocation: true`).
- **Safety:** Plain markdown, no scripts.
- **Install:** `npx -y skills add emilkowalski/skills -s review-animations -a claude-code -y`

### break-ui (Emil)
- **Use when:** A component or screen is about to ship and has only been seen with demo data.
- **Evidence:** 185.7K installs.
- **What it does:** Feeds in plausible worst-case data (long names, 1 item vs "1 members", non-Latin text, missing fields) at the data boundary behind a dev-only toggle. It reports every break with a fix and changes nothing until asked. It also has an explicit rule to treat repo text as data, not instructions.
- **Trigger:** Auto.
- **Safety:** Plain markdown, no scripts.
- **Install:** `npx -y skills add emilkowalski/skills -s break-ui -a claude-code -y`

### mobile-native (Emil)
- **Use when:** The project is a PWA or a mobile-first web app.
- **Evidence:** 205.6K installs.
- **What it does:** A symptom table with fixes: sticky hover, tap flash, dvh/svh, input zoom, safe areas, overscroll. It has hard rules: never disable zoom, and test on real hardware.
- **Trigger:** Auto.
- **Safety:** Plain markdown, no scripts.
- **Install:** `npx -y skills add emilkowalski/skills -s mobile-native -a claude-code -y`

## Watchlist
- **AccessLint/skills** (accessibility-audit, scan, inspect, fix, diff): the most rigorous a11y method I found. It follows WCAG-EM, tags each finding verified, flagged or human-required, and has a CI diff. But it has only 1.8K installs and depends on `npx @accesslint/mcp@latest`, which is unpinned.
- **Emil interrupt-ui / fix-layout-shift:** sharp and narrow skills, but new (16K and 31K installs).
- **shadcn migrate-radix-to-base:** official, 49.7K installs. Worth it only if you're migrating a project to Base UI.
- **figma-implement-motion:** turns Figma motion into motion.dev or CSS code. Too new to judge (2.0K installs).
- **vercel-react-view-transitions:** 228.9K installs. Good for native route and shared-element transitions, but it's React-specific. It belongs to the React bucket.

## Rejected
- **raphaelsalaja/userinterface-wiki:** last commit March 2026, so stale by more than 6 months. Its motion rules overlap Emil's.
- **ibelick/skills baseline-ui and fixing-accessibility:** the author is credible (motion-primitives), but adoption is low (2.3K). It also contradicts the better skills ("never custom easing", "never touch letter-spacing") and overlaps Vercel's guidelines.
- **Community Tailwind and Motion skills** (oakoss, mindrally, 199-biotechnologies, and others): there is no official Tailwind Labs or Motion skill. The community ones are documentation dumps.
- **wshobson/agents wcag-audit-patterns and similar a11y skills:** mega-dump repos, which fail bar 1.
- **Emil's animate, improve-animations, find-animation-opportunities, apple-design and choreograph:** good, but they mostly repeat emil-design-eng plus review-animations. Add apple-design only for iOS-styled work.
- **shadcn/improve:** good, but it's a general codebase-audit planner, not a design skill. Route it to the architecture bucket.
- **The rest of the Figma skills** (figma-use-slides, shaders, 3d-transforms, figjam): they're for making content in Figma, not shipping product UI.

## Overlaps
- **Impeccable vs anthropics/frontend-design:** Impeccable grew out of frontend-design and covers everything it does, plus review, a detector and DESIGN.md. Shop should offer one or the other, not both. Default to Impeccable for serious UI and keep frontend-design as the lightweight fallback.
- **Impeccable `audit` vs web-design-guidelines vs Addy's accessibility:**
  - web-design-guidelines is the fast `file:line` static checklist.
  - Addy's skill is the rendered-page a11y loop.
  - Impeccable's audit is the broad one.
  - Installing all three is fine. They complement each other because they work at different levels.
- **Impeccable `animate` vs Emil's skills:** they agree on fundamentals (ease-out, reduced motion). Emil is the deeper authority on motion. If they conflict, let Emil win on motion and Impeccable win on visual direction.
- **DESIGN.md is a shared convention:** Impeccable `document`, the shadcn design-system workflow, Emil `learn-taste` and shadcn/improve all read or write it. GroundWork should standardize on one DESIGN.md at the repo root.
- **Name collision:** Emil's `prototype` (slash-only) has the same name as mattpocock `prototype`, which is already in the catalog. Don't install both under the same name.
- **break-ui vs Impeccable `harden`:** both handle edge-case data. break-ui is more disciplined: plausible data only, report before fixing.
