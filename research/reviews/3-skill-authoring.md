# Review 3: Skill authoring quality (kickoff, retrofit, shop, craft, CLAUDE.global.md)

Checked against: Anthropic's skill authoring best practices (platform.claude.com), and the Claude Code docs on skills, memory and hooks (code.claude.com), plus the real SKILL.md files of the third-party skills GroundWork references (fetched from raw.githubusercontent.com).

**Verdict: Ready after fixes.** The skill bodies are tight. What needs fixing is the global block, which is written for one person, and the places where the skills step on each other.

## BLOCKER

**B1. `CLAUDE.global.md` is about the owner, yet bootstrap installs it into every repo on a colleague's machine.** `CLAUDE.global.md:4,21,27`. VERIFIED.
- Line 21 says "I'm a product designer", so engineers who install it get treated as designers.
- Line 27 says to check `gh api user -q .login`, but gives no login to compare against (that value lives in `config.sh`, which the agent never sees). The check can't be carried out, and on a managed laptop signed in to a work GitHub account it invites refusals.
- Line 4 says to offer `/kickoff` when there is "no `PROJECT_BRIEF.md`". That covers every existing work repo, and it contradicts line 5, which says to offer `/retrofit` there.
- "offer `/retrofit` once" can't be tested, because the agent has no memory across sessions.

Fix: replace the Starting, Talking and Safety sections with:
```
## Starting
- Empty or brand-new folder: offer /kickoff before writing code. If the user says "just build", skip it.
- Existing codebase with no PROJECT_BRIEF.md: don't offer anything unprompted. Mention /retrofit only if the user asks about setup.
- PROJECT_BRIEF.md and DESIGN.md hold scope and design decisions. Read them when a task touches either.
## Talking to me
- <!-- edit: your role --> When I use everyday words for a technical idea, name the proper term once, then use it.
## Safety
- Ask before creating remote repos, pushing, deleting files, or installing anything globally.
```
Move the GitHub-login rule into `newproject`, which already enforces it.

**B2. Kickoff runs shop before the files that shop writes to exist.** `kickoff/SKILL.md:61-72`, `shop/SKILL.md:56-57`. VERIFIED by reading the step order.
- Step 4 runs shop, which fills in "Skills for this project" in the project `CLAUDE.md` and then commits.
- But step 5 is where `CLAUDE.md` is created and `git init` runs.
- Result: if you type `/kickoff` in a plain folder, the commit fails, or the agent makes a stub `CLAUDE.md` that step 5 then overwrites.

Fix: swap the steps. Make "Set up the project" step 4, including the `CLAUDE.md` skeleton and `git init`, and "Shop for skills" step 5. Add to shop step 6: "If the project `CLAUDE.md` has no 'Skills for this project' section, add one."

## SHOULD-FIX

**S1. The descriptions overlap, so the wrong skill can fire.** `retrofit/SKILL.md:3`, `shop/SKILL.md:3`. VERIFIED.
- Both descriptions contain "what am I missing".
- retrofit's "add skills to this project" and shop's "what skills should this project use" mean the same thing.
- retrofit's "set this project up properly" overlaps Anthropic's `claude-automation-recommender`, which triggers on "asks how to first set up Claude Code for a project".
- craft's "reviewing code" overlaps the bundled `/code-review` and mattpocock's `code-review`.
- Every description spends characters on "when the user types /x", which does nothing: typing the slash command invokes the skill directly.

Rewrites (third person, with explicit "Not for" lines):
- **retrofit**: `Sets up an existing, already-underway codebase for Claude Code: reads the code and git history, fixes or creates the project CLAUDE.md, finds gaps in tests and tooling, then hands off to the shop skill. Use when the user asks to set up or onboard an existing repo. Not for empty folders (kickoff) or for choosing skills alone (shop).`
- **shop**: `Chooses and installs a small, vetted set of third-party agent skills for the current project from GroundWork's curated catalog. Use when the user asks which skills a project should use, or wants to add, refresh or prune project skills, or when kickoff or retrofit reaches its skills step. Not for hooks, MCP servers or general Claude Code setup.` Also add `argument-hint: [refresh]`.
- **craft**: `Quality bar for writing and changing code: match existing patterns, deep modules, honest names, no speculative abstraction, a slop checklist, and a polish pass that runs the project's proof commands. Use when writing or changing code and before reporting a coding task done. Not for reviewing someone else's PR.`
- **kickoff**: drop "new project" as a bare trigger. In a work repo it fires on "create a new project in Xcode".

**S2. The generic names can override a team's own skills.** VERIFIED mechanism, SUSPECTED real collisions.
- The skills docs say that when names collide, "personal over project". A repo's own `.claude/skills/craft` or `shop` would therefore be silently replaced by GroundWork's personal copy.
- Fix: ship GroundWork as a plugin. Plugin skills are namespaced (`/groundwork:kickoff`), and per the docs, "Both load".
- Or prefix the names: `gw-kickoff` and so on.

**S3. Lean mode contradicts craft and kickoff, and the agent never sees the precedence rule.** VERIFIED.
- `hooks/lean-instruction.md:44-45` says "no re-reading files you just wrote. Close with at most two lines."
- craft's polish pass says "Re-read the full diff" and asks for a fuller report (`craft/SKILL.md:45,49`).
- Lean mode also says "Never build a verification harness… the task didn't ask for". Kickoff says to set up test runners in the first slice (`kickoff/SKILL.md:68`).
- "An explicit test request or `/tdd` still wins" appears only in README and the catalog, never in context. mattpocock's `tdd` only triggers when the user asks for test-first work.
- Fix: in `session-start.sh`, after the lean block, echo: `GroundWork precedence: lean mode governs how you look things up. It does not override the craft polish pass, kickoff's proof-command setup, or any test the user or a skill asks for.`

**S4. The domain vocabulary and decisions are kept in two places.** VERIFIED.
- Kickoff writes them to `PROJECT_BRIEF.md` (Vocabulary and Decision log). craft and the project template point there (`craft:20`, `claude-project-template.md:26`).
- The global-core `domain-modeling` skill is model-invoked "when discussing codebase terminology… or recording… an ADR", and it writes `GLOSSARY.md` and `docs/adr/`.
- Kickoff's vocabulary pass will trigger both, which leaves two sources of truth.
- Fix: pick one. Either have the brief say "Vocabulary: see GLOSSARY.md", or drop `domain-modeling` from the core.

**S5. Retrofit gives `claude-md-improver` no length budget.** `retrofit/SKILL.md:35`. VERIFIED.
- `claude-md-improver` has no line cap. Its report has a "Recommended additions" section and recommends sections such as Architecture and Gotchas.
- It also scans every `CLAUDE.md` in the repo, which is noisy in a monorepo.
- Fix: `Run claude-md-improver on ./CLAUDE.md only. Tell it the budget is about 80 lines, so every addition must come with a cut.`

**S6. Several shop instructions point at things that don't exist or don't resolve.**
- (a) `shop:43` refers to the catalog's "read" list. There is no such list. Change it to "every skill not in catalog.md". VERIFIED.
- (b) `shop:27` says to check only `~/.claude/skills/`. That misses skills from plugins and managed settings. Change it to "skills in your available-skills listing, plus `disable-model-invocation` skills found in `~/.claude/skills/` and `.claude/skills/`".
- (c) `shop:31` locates `research/` via `readlink -f`. Relative paths from the skill folder break with the Read tool: I tested `~/.claude/skills/shop/../../research/a.md` and it normalised to `~/.claude/research` ("File does not exist"). VERIFIED. The same reliance applies to retrofit's `../kickoff/...`. Fix: commit a relative symlink `skills/shop/research -> ../../research` and reference `research/<n>-*.md` next to the skill. I tested this through a symlinked skill folder and the Read tool resolved it. VERIFIED.

**S7. Retrofit and shop change team repos without asking.** `shop:55-57`, `retrofit:34`.
- They write `CLAUDE.md` and `.claude/skills/`, then commit, in what for colleagues is a shared repo.
- Fix: add to retrofit step 3: `If this repo is shared, ask whether changes go to the team (commit CLAUDE.md and .claude/skills/) or stay personal (CLAUDE.local.md, uncommitted).`
- Also handle repos that use `AGENTS.md`: edit it, don't create a parallel `CLAUDE.md`.

**S8. Some references assume skills that may not be installed.**
- `craft:35` names only `frontend-design`, which `bootstrap.sh --impeccable` removes. VERIFIED. Change it to "`impeccable` or `frontend-design`, whichever is installed".
- `CLAUDE.global.md:23` suggests `/reframe`, `/unslop` and others even when `--core` wasn't run. Add "(if installed)".

## NICE-TO-HAVE

- **Version-dated advice in the skill bodies.** The Next.js "16.3+" advice appears three times (`kickoff:69`, `retrofit:36`, the catalog). It is time-sensitive, which the best practices say to avoid in skill bodies. Keep it only in the catalog, and make kickoff step 5 say "add catalog non-skill recommendations".
- **Name the tool.** "the ask-question tool" (`kickoff:28`, `retrofit:25`) should be "the `AskUserQuestion` tool".
- **craft's thresholds disagree.** It says "two real cases" for abstractions (`:19`) but "three times" for extraction (`:30`). Use one rule.
- **Retrofit's first pass is unbounded.** It reads `docs/` and `git log --stat -10` in one pass, which runs against "read narrowly". Bound it: list `docs/`, open only the index, and use `git log --stat -10 | head -80`.
- **The two names for skipping don't match.** CLAUDE.global says "just build"; kickoff calls the mode "Just describe it". Use one term.
- **No evals.** The best practices ask for at least 3 evaluations per skill. Add should-trigger and should-not-trigger prompts for kickoff, retrofit and shop (skill-creator's description tuning does this).
- **catalog.md lacks a contents list.** It is 172 lines, and the guidance is that reference files over 100 lines get a table of contents.

## What's genuinely good

- The bodies are short (49 to 81 lines), and the templates sit in separate files that are linked one level deep, which is textbook progressive disclosure.
- The slash-only claims are correct. `reframe`, `sharpen`, `create-verification-skill` and `grill-me` all set `disable-model-invocation: true` (VERIFIED upstream).
- The approval gates are explicit and concrete, and "never propose a skill whose instructions you haven't read" is a strong rule.
