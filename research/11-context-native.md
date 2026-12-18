# Claude Code's native context and memory features (verified 2026-12-18)

## Bottom line

Claude Code already ships a four-tier context system, and GroundWork should build on it rather than replace it. The tiers are: (1) **always-on**: CLAUDE.md/AGENTS.md, unscoped rules, the first 200 lines of auto memory's MEMORY.md, and skill names and descriptions; (2) **lazy, path-triggered**: nested CLAUDE.md files and `paths:` rules; (3) **on-demand**: skill bodies, memory topic files, docs read with tools; (4) **isolated**: subagents that return summaries. The hard numbers: CLAUDE.md under 200 lines, MEMORY.md 200 lines/25KB, skill listing 1% of the window with 1,536 characters per entry, skill re-attach after compaction 5k tokens per skill and 25k total, lazy-file cap 40k characters on 200K windows, and hook injections capped at 10k characters. Compaction reloads tier 1 from disk but drops tier 2 until it is triggered again. Two facts matter most for GroundWork as a plugin: a plugin's own CLAUDE.md is **not loaded**, and Anthropic now says to write down only what Claude can't learn from the repo.

## 1. Memory files (CLAUDE.md hierarchy)

- **Scopes, in load order:** managed policy (`/Library/Application Support/ClaudeCode/CLAUDE.md`, `/etc/claude-code/CLAUDE.md`, `C:\Program Files\ClaudeCode\CLAUDE.md`), user `~/.claude/CLAUDE.md`, project `./CLAUDE.md` or `./.claude/CLAUDE.md`, local `./CLAUDE.local.md` (gitignored). — https://code.claude.com/docs/en/memory.md
- **When they load:** files in the working directory and every ancestor load at launch and are concatenated, not overridden. Order runs from the top directory down, with CLAUDE.local.md after CLAUDE.md in each directory. Subdirectory CLAUDE.md files load "once Claude reads, writes, or edits another file in that subdirectory". — same URL
- **Where it sits:** CLAUDE.md "is delivered as a user message after the system prompt", so it is guidance, not enforcement. Use hooks or `permissions.deny` for anything that must hold. — same URL
- **@imports:** `@path` works with paths relative to the importing file and recursion up to 4 hops. Imports inside code spans are skipped. Imports from outside the project need a one-time approval. Imports "don't reduce its context cost". — same URL
- **HTML comments** (`<!-- -->`) are stripped before injection and cost zero tokens. — same URL
- **AGENTS.md** (v2.1.277+) is read only when no CLAUDE.md or CLAUDE.local.md sits in the working directory or above it. The `/config` setting **Project instructions** can be `claude-md-or-agents-md` (the default), `claude-md-and-agents-md`, `claude-md` or `managed-only`. The recommended interop is a CLAUDE.md that contains `@AGENTS.md` plus any Claude-specific lines. Don't print AGENTS.md from a SessionStart hook, because that duplicates it. — same URL
- **Size:** "target under 200 lines per CLAUDE.md file". `/status` warns at 40,000 characters per file on a 200K window. Files over 4 MiB are skipped. Lazily loaded files are cut at 40k characters (200K window) or 150k characters (1M window on later models). — same URL
- **Maintenance tools:** `/doctor prompt-audit` (v2.1.283+) finds stale or conflicting instructions. `/doctor` proposes trims. `claudeMdExcludes` skips files. — same URL
- **Best-practices update:** "Describe your architecture and file layout in CLAUDE.md" is now listed as dropped advice ("Only write down what isn't in there"), and so is ALL-CAPS emphasis. — https://code.claude.com/docs/en/best-practices (via search https://code.claude.com/docs/.well-known/search?q=customize%20compaction%20instructions)

## 2. `.claude/rules/`

- `.md` files are found recursively. A rule without frontmatter loads at launch like `.claude/CLAUDE.md`. User rules live in `~/.claude/rules/` and load before project rules. — https://code.claude.com/docs/en/memory.md
- **Frontmatter:** `paths` is the only field read. It takes a YAML list or a comma-separated string of globs, including braces like `src/**/*.{ts,tsx}`. Bad YAML makes the rule load as unscoped. — same URL
- **Load trigger:** Read, Write or Edit on a matching file, or a single-file `cat`/`head`. — same URL
- **Limits:** brace expansion is budgeted at 1,000 patterns or 4 MiB. Path rules share the lazy-file character cap. Symlinks that point outside the project need import approval. — same URL
- **Compaction:** path rules are "summarized away" and come back only on the next matching file access. Anything that must persist belongs in an unscoped rule or the root CLAUDE.md. — https://code.claude.com/docs/en/context-window.md

## 3. Automatic memory

- **Auto memory is ON by default** in local sessions. It is off in self-hosted environments. Turn it off with `/memory`, `autoMemoryEnabled: false` or `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`. — https://code.claude.com/docs/en/memory.md
- **What it writes:** typed notes (`user`, `feedback`, `project`, `reference`). It skips anything derivable from the code or already in CLAUDE.md. — same URL
- **Where:** `~/.claude/projects/<project>/memory/`, holding a `MEMORY.md` index and one topic file per memory, shared across worktrees. `autoMemoryDirectory` changes the location. Only the first **200 lines or 25KB** of MEMORY.md load. Topic files load on demand, and a write that goes over the limit returns an error telling Claude to rewrite the index. — same URL; https://code.claude.com/docs/en/errors#memory-index-is-over-its-read-limit
- **Change in v2.1.348 (Dec 15, 2026):** MEMORY.md "is no longer presented to Claude as instructions it must follow exactly; put strict rules in CLAUDE.md". — https://code.claude.com/docs/en/changelog.md
- **`/memory`** lists and opens CLAUDE.md files, toggles auto memory and opens the memory folder. Asking Claude to "remember X" saves to auto memory. To put something in CLAUDE.md, ask for that explicitly. — https://code.claude.com/docs/en/memory.md
- **`#` shortcut:** it was added in v0.2.54 (Apr 2, 2025) per https://code.claude.com/docs/en/changelog#0-2-54, but it is **absent** from today's Quick commands table (https://code.claude.com/docs/en/interactive-mode.md). That it was removed is UNVERIFIED; I found no removal entry.
- **Subagent memory:** the `memory: user|project|local` frontmatter gives a subagent its own directory (for example `.claude/agent-memory/<agent>/`) with the same 200-line index. — https://code.claude.com/docs/en/sub-agents.md

## 4. Skills progressive disclosure

- **Always paid:** name plus description on every turn. **On invoke:** the body, which then stays in context. Supporting files are read on demand. `disable-model-invocation: true` takes the description out of context entirely. — https://code.claude.com/docs/en/skills.md; https://code.claude.com/docs/en/features-overview.md
- **Budgets:** `description` plus `when_to_use` is capped at 1,536 characters (configurable with `skillListingMaxDescChars`). The whole listing is capped at **1% of the context window** (`skillListingBudgetFraction`, or `SLASH_COMMAND_TOOL_CHAR_BUDGET`). When the listing overflows, descriptions of the least-used skills are dropped and only their names remain. `skillOverrides` accepts `on`, `name-only`, `user-invocable-only` or `off`. — https://code.claude.com/docs/en/skills#skill-descriptions-are-cut-short; https://code.claude.com/docs/en/settings-reference#skilllistingbudgetfraction
- **Body:** keep SKILL.md under 500 lines. After compaction a skill is re-attached with its first 5,000 tokens, under a 25,000-token combined budget filled newest-first, so put critical instructions at the top. — https://code.claude.com/docs/en/skills.md; https://code.claude.com/docs/en/context-window.md
- **Other mechanics:** `` !`cmd` `` injects live output at render time. `paths:` frontmatter scopes a skill to files. Skills reload live, and `/skill-doctor` reports cost and usage. — https://code.claude.com/docs/en/skills.md; https://code.claude.com/docs/en/commands.md
- Anthropic's own framing has three levels (metadata, SKILL.md, linked files) and advises installing skills only from trusted sources and auditing them. — https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills (Oct 16, 2025)

## 5. Visibility and management

- **`/context [all]`** shows a usage grid, per-file memory files and suggestions. **`/compact [instructions]`** summarizes with an optional focus. **`/autocompact <tokens>`** sets the compaction window. **`/clear`** starts a new conversation that can be resumed. **`/resume`** reopens one. **`/rewind`** can "Summarize from here". — https://code.claude.com/docs/en/commands.md
- **Auto-compaction:** on 1M-window models the default `auto` window is 400K, and compaction fires around 367K. Idle compaction also exists. — https://code.claude.com/docs/en/model-config#compaction-near-400k-on-a-1m-model
- **What survives compaction:** the root CLAUDE.md, unscoped rules, auto memory, skill descriptions and the plan file are reloaded from disk. On v2.1.345+, paths of the 5 most recent files come back. Context injected by earlier hooks gets summarized. — https://code.claude.com/docs/en/context-window.md
- **Steering the summary:** a "Compact Instructions" section in CLAUDE.md, with a free-form header. — https://code.claude.com/docs/en/how-claude-code-works#when-context-fills-up; https://code.claude.com/docs/en/agent-sdk/agent-loop#automatic-compaction
- **Hooks:**
  - `SessionStart` has matchers `startup|resume|clear|compact|fork`; its stdout or `additionalContext` is added to context. The `compact` matcher is the documented way to re-inject state. — https://code.claude.com/docs/en/hooks-guide.md
  - `PreCompact` (`manual|auto`) receives `custom_instructions`, can block with exit 2, and its stdout "becomes instructions for the compaction summary". — https://code.claude.com/docs/en/hooks.md
  - `additionalContext` works on SessionStart, SubagentStart, UserPromptSubmit, Pre/PostToolUse, Stop and others. It is capped at **10,000 characters**; anything over that is saved to a file with a 2,000-character preview. — https://code.claude.com/docs/en/hooks.md
  - `InstructionsLoaded` fires on every CLAUDE.md or rules load, with reasons `session_start`, `nested_traversal`, `path_glob_match`, `include` and `compact`. It is observe-only. — https://code.claude.com/docs/en/hooks#instructionsloaded

## 6. Subagents

- Built-ins: Explore (read-only, parent's model), Plan, and general-purpose. **Explore and Plan start without CLAUDE.md** or git status. Custom agents get CLAUDE.md unless they set `omitClaudeMd`, and they never see the parent conversation (forks are the exception). — https://code.claude.com/docs/en/sub-agents.md; https://code.claude.com/docs/en/features-overview.md
- **Frontmatter:** `tools`, `disallowedTools`, `model` (sonnet, opus, haiku, fable, an ID, or inherit), `skills` (up to 32 preloaded in full), `memory`, `hooks`, `maxTurns`, `isolation: worktree`, `autoCompactWindow`, `omitClaudeMd`. Nesting goes up to 3 levels deep. — https://code.claude.com/docs/en/sub-agents.md
- **Summaries:** only the summary and a small metadata trailer return to the parent (https://code.claude.com/docs/en/context-window.md). Anthropic suggests condensed summaries of "often 1,000–2,000 tokens" (https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents). The best-practices page now says subagents are for parallelism, noisy output and independent review, not "a better answer".

## 7. Output styles, plugins, recent changes

- An output style is sent with every request. Custom styles drop the coding instructions unless `keep-coding-instructions: true`. A plugin style with `force-for-plugin: true` overrides the user's choice. Styles don't apply to non-fork subagents. — https://code.claude.com/docs/en/output-styles.md
- **Plugins:** "A `CLAUDE.md` at the plugin root isn't loaded as context… put them in a skill." Plugins can ship skills, agents, hooks, MCP servers, output styles, workflows and monitors. — https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout
- **Changelog, Dec 9–17, 2026** (only this window was readable; earlier entries are UNVERIFIED by date):
  - 2.1.347: `CLAUDE_CONFIG_DIR` stops loading `~/.claude` instructions (breaking). Compaction now tells Claude which skills were truncated.
  - 2.1.348: MEMORY.md is no longer treated as strict rules. `/memory` added to some cloud sessions.
  - 2.1.345: hooks now receive `context_window.context_window_size`.
  - 2.1.346: background MCP results over 50k characters are saved to a file.
  - Source: https://code.claude.com/docs/en/changelog.md
- **Features dated by version only:** AGENTS.md (2.1.277), prompt-audit (2.1.283), skill descriptions rebuilt after compaction (2.1.304), lazy-file cap (2.1.309).

## 8. Anthropic's context-engineering guidance

- **Effective context engineering** (Sep 29, 2025): context is "a finite resource with diminishing marginal returns". Aim for "the smallest possible set of high-signal tokens". Write prompts at the "right altitude". Keep tools minimal. Prefer just-in-time retrieval through lightweight identifiers. Claude Code is the hybrid model: CLAUDE.md up front, grep/glob just in time. For long horizons it lists compaction, structured note-taking and subagents. — https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents
- **Long-running harnesses** (Nov 26, 2025): an initializer agent plus incremental coding agents. Use a progress file, a JSON feature list ("less likely to overwrite") and git history as memory. Each session starts by reading the logs and progress files. — https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
- **Harness design** (Mar 24, 2026): a reset with a structured handoff versus compaction; the "context anxiety" that forced resets faded with Opus 4.5. Every harness part "encodes an assumption about what the model can't do", so prune them as models improve. — https://www.anthropic.com/engineering/harness-design-long-running-apps
- **Components of agent memory** (Nov 6, 2026):
  - The layers are transcripts, notes, representations such as wikis, and the always-injected top layer, which must stay small.
  - Tell Claude "what memory is for, but not how to use it". Rigid rules like "record only failures" hurt stronger models.
  - Use one writer per page.
  - Offline "dreaming" checks notes against transcripts to fix stale or wrong memories.
  - Source: https://www.anthropic.com/engineering/components-of-agent-memory

## Implications for GroundWork's context layer

1. **Tier 0, always-on (generated CLAUDE.md):**
   - Keep it at ≤100–150 lines, well under 200 and roughly ≤2k tokens.
   - Include only what isn't derivable from the repo: commands, the non-default conventions the interview surfaced, verification steps, and pointers.
   - Add a short "Compact Instructions" section.
   - Don't `@import` the brief, because that costs the same as inlining it. Reference it by a path in backticks so Claude reads it on demand.
   - Put provenance and "last verified" metadata in HTML comments, which are free.
   - If `AGENTS.md` exists, write a CLAUDE.md that `@AGENTS.md`-imports it and adds Claude-only lines. Never overwrite an existing CLAUDE.md or AGENTS.md: propose a diff instead.
2. **Tier 1, scoped:**
   - Put stack- or directory-specific conventions in `.claude/rules/*.md` with `paths:`, each well under 40k characters.
   - Anything that must survive compaction goes in an unscoped rule or the root CLAUDE.md.
3. **Tier 2, on-demand (vetted skills):**
   - Install few skills. Every model-invocable skill costs description tokens on every turn, and the listing is capped at 1% of the window.
   - Lint vetted skills: description ≤~300 characters with the use case first, SKILL.md <500 lines, critical rules within the first 5k tokens.
   - Mark GroundWork's own entry points (interview, shopper, verify) `disable-model-invocation: true` so they cost zero until called.
   - Use `skillOverrides: name-only` for low-priority skills, and audit with `/skill-doctor`.
4. **Tier 3, learned (workflow-learning feature):**
   - Don't write into Claude's auto-memory directory, which is Claude-owned and has one writer per page.
   - Use a dedicated subagent (for example a stack-evaluator) with `memory: user` for cross-project workflow patterns, or `project` for repo-specific ones. Keep its MEMORY.md index under 200 lines.
   - Give it a purpose statement rather than rigid rules.
   - Consider a periodic "dreaming" pass that re-checks notes against transcripts, and a `Stop` hook that proposes CLAUDE.md updates. The docs suggest that hook; it should propose, not auto-apply.
5. **Hooks to use:**
   - `SessionStart` with the `compact` matcher to re-inject a tiny state pointer (current phase, brief path, open verification items) well under 10k characters.
   - `InstructionsLoaded` for observability and tests.
   - Optionally `PreCompact` stdout to steer the summary.
6. **Hooks to avoid:**
   - Per-turn `UserPromptSubmit` injection, which pays tokens on every prompt.
   - Re-printing CLAUDE.md or AGENTS.md from hooks, which duplicates them.
   - `force-for-plugin` output styles, which override user choice.
7. **Plugin packaging:** GroundWork's own guidance must ship as skills or hooks. A plugin-root CLAUDE.md is ignored, and `claude plugin validate` warns about it.
8. **Subagents:** use them for research, vetting and verification, returning ≤1–2k-token summaries. Remember that Explore and Plan don't see CLAUDE.md, so pass essential context in the prompt or use custom agents with preloaded `skills:`.
9. **Freshness:** run `/context all` checks in verification, run `/doctor prompt-audit` periodically, re-audit after model releases, and prune rules that compensate for old model limits.
