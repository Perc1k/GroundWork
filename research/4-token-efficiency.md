# Bucket 4: Token efficiency and context economy

**Main finding:** In this bucket, most of the advertised savings do not show up on the bill. Four paired A/B studies on real coding tasks found this:
- Output-terseness tools save little: caveman cut output by 8.5%, not 65% ([JetBrains](https://blog.jetbrains.com/ai/2026/07/speak-to-ai-agents-like-cavemen-tosave-tokens/)).
- Tool-output compressors often *raise* cost: rtk was +7.6% at low effort ([JetBrains](https://blog.jetbrains.com/ai/2026/07/rtk-claude-code-token-savings/)), and RTK-ML was +6.8% ([arXiv 2607.12161](https://www.alphaxiv.org/abs/2607.12161)).

The reason is where Claude Code's bill goes. Cache creation is 44% of cost and cache reads are 35%. Output is about 10%, and tool output is only about 3%. Across tasks, token cuts and cost cuts barely correlate (r = 0.15). What actually works: **fewer turns, smaller standing context, and less reading.** The rubric bar plus this rule (paired cost data, or a mechanism that clearly cuts reading) leaves very little standing.

## Include: core

**1. benjamin-plus** (rubric exception: delivered as a hook, not a SKILL.md)
- **Repo:** JetBrains/benjamin-plus-skill, file `injected-instruction.md` (58 lines, about 745 tokens)
- **Author:** JetBrains (Denis Shiryaev; a second JetBrains owner is listed in CODEOWNERS). It came out of the same paired-A/B program that debunked caveman and rtk.
- **Evidence** (EXPECTED-RESULTS.md, 80 paired SkillsBench tasks, Claude Code + Sonnet 5 at low effort):
  - Median cost −17.9% (p=0.005), total tokens −21.9%, turns −20%.
  - Quality: 7 tasks better, 5 worse, 68 tied (p=0.77).
  - A separate Codex/Java SWE-bench run (675 pairs) gave −4.4% cost [−7.5, −1.5] with solve rate unchanged.
  - Same-day v5 run: −10%, not significant. Expect −10 to −18% at best, and probably less on Opus at high effort, since rtk's effect also vanished at high effort.
- **What it does:** Five rules:
  - Gather facts in one recon pass.
  - "Keyhole" reads: `head`, `grep -m`, or offset/limit, never truncating data it will transform.
  - Probe all dependencies once.
  - The task's own check defines done; when it passes, stop.
  - Poll running commands at 30s or longer.
- **Trigger:** Always on via a SessionStart hook with matcher `startup|resume|clear|compact`. The authors measured that **installing it as a skill folder saved nothing (−0.5%)**: agents spent a median of 3 steps hunting for SKILL.md, with 73% path misses.
- **Dependencies:** none.
- **Safety:** MIT. The hook is one `cat` of a markdown file: no network, no writes.
- **Install:** Don't use `npx skills add`. Vendor `injected-instruction.md` into `groundwork/hooks/` (pin it to the repo's SHA256SUMS) and emit it from the existing `session-start.sh`, or from a second SessionStart entry with the matcher above.
- **Watch-out:** It says "never build a verification harness the task didn't ask for." That is compatible with `tdd` when TDD is requested, but worth knowing about.

**2. ast-grep-outline**
- **Repo:** ast-grep/agent-skill, `ast-grep/skills/ast-grep-outline/SKILL.md`
- **Author:** the ast-grep maintainers (official org; last commit 2026-12-11, synced to ast-grep 0.51).
- **Evidence:**
  - 3.3K installs on skills.sh (the sibling `ast-grep` skill has 21.7K).
  - My own spot check on honojs/hono: the `src/` outline was 9 KB versus 781 KB of `.ts` source. Single files came out at 2–9% of full size (`hono-base.ts`: 13.7 KB to 0.57 KB).
  - No paired agent A/B exists yet.
  - It applies Anthropic's own "just-in-time retrieval" guidance ([context engineering post](https://anthropic.com/engineering/effective-context-engineering-for-ai-agents)).
- **What it does:** Read code in stages: search, then `ast-grep outline <file|dir>` (declarations, members, and line numbers), then open only the line range you need. It is also a cheap code map of exports and imports.
- **Trigger:** auto (no `disable-model-invocation`).
- **Dependencies:** the `ast-grep` CLI, 0.51+ (`brew install ast-grep` or `npm i -g @ast-grep/cli`). I confirmed `outline` works in 0.51.4.
- **Safety:** prose only, no scripts.
- **Install:** `npx -y skills add ast-grep/agent-skill -s ast-grep-outline -a claude-code -y` (name confirmed with `-l`)

**3. claude-md-improver**
- **Repo:** anthropics/claude-plugins-official, `plugins/claude-md-management/skills/claude-md-improver/SKILL.md`
- **Author:** Anthropic.
- **Evidence:**
  - 17.9K installs on skills.sh.
  - tessl: Quality 92%, Impact 92% (1.39x over baseline across 3 evals), Snyk security scan passed.
- **What it does:** Finds every CLAUDE.md, scores each one 0–100 on a 6-criterion rubric (conciseness and currency included), and prints a report. It then shows proposed diffs and edits only after you approve.
- **Trigger:** auto, on "audit/improve CLAUDE.md".
- **Dependencies:** none.
- **Safety:** writes only to CLAUDE.md files, and only after approval. Frontmatter limits tools to Read, Glob, Grep, Bash, and Edit.
- **Caveat:** It leans toward *adding* content. Pair it with Anthropic's "under 200 lines" rule ([costs doc](https://code.claude.com/docs/en/costs)) and GroundWork's own ~80-line rule in kickoff.
- **Install:** `npx -y skills add anthropics/claude-plugins-official -s claude-md-improver -a claude-code -y` (confirmed)

## Include: situational

**ast-grep**
- **Repo:** ast-grep/agent-skill, `ast-grep/skills/ast-grep/SKILL.md` (424 lines, plus `references/rule_reference.md`)
- **Author:** official ast-grep org.
- **Evidence:** 21.7K installs.
- **What it does:** Turns a natural-language query into an ast-grep rule, tests it on a sample file, then runs it. It has a built-in verify step.
- **When to use:** large or unfamiliar codebases, codemods and refactors, or "find every X that lacks Y" questions that would otherwise mean grepping and reading many files.
- **Trigger:** auto.
- **Dependencies:** the ast-grep CLI.
- **Safety:** writes temporary test files for rules.
- **Install:** `npx -y skills add ast-grep/agent-skill -s ast-grep -a claude-code -y`

**session-report**
- **Repo:** anthropics/claude-plugins-official, `plugins/session-report/skills/session-report/`
- **Author:** Anthropic.
- **Evidence:** 5.6K installs.
- **What it does:** Builds an HTML report from local transcripts covering tokens, cache-hit rate, cache breaks, subagent and skill share, and the most expensive prompts, plus 3–5 findings.
- **When to use:** once a project has a few weeks of sessions and the bill feels high. You measure before you optimize.
- **Trigger:** auto.
- **Safety:**
  - Ships `analyze-sessions.mjs`, which I audited: Node `fs` only, no network.
  - It reads `~/.claude/projects` (outside the project, read-only) and writes the HTML to the current folder and `/tmp`.
  - The template loads Google Fonts when you open it.
  - Overlaps with the built-in `/usage` breakdown (and its `f` to fix shortcut). Prefer `/usage` first.
- **Install:** `npx -y skills add anthropics/claude-plugins-official -s session-report -a claude-code -y` (confirmed)

## Techniques and Claude Code features worth encoding (not skills)

These are levers with evidence. GroundWork can put them into `CLAUDE.global.md`, kickoff, or hooks:

- **Delivery matters more than wording.** Rules that should always apply belong in a hook or CLAUDE.md, not a skill:
  - benjamin-plus saved nothing as a skill folder.
  - Ponytail never activated itself in 10 sessions ([JetBrains](https://blog.jetbrains.com/ai/2026/07/ponytail-skill-claude-tested/)).
  - Vercel: a compressed docs index in AGENTS.md scored a 100% pass rate, against 53% for a skill and 79% for a skill with an explicit instruction. Compressing the index from 40 KB to 8 KB lost nothing ([Vercel](https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals)).
  - Rule of thumb: always-needed *pointers* go in CLAUDE.md, *procedures* go in skills.
- **Lean CLAUDE.md:**
  - Anthropic says under 200 lines, and to move workflow-specific instructions into skills.
  - Add a `# Compact instructions` section so `/compact` keeps decisions and test output.
- **Session hygiene:**
  - `/clear` between unrelated tasks (it costs nothing; `/compact` is itself a large request).
  - `/context` and `/usage` to see what's using space.
  - Prefer CLIs like `gh` over MCP servers.
- **Subagents for verbose work** (tests, logs, docs): Anthropic's guidance is to return condensed summaries of about 1–2K tokens. Note that subagents add total tokens; they protect the main context, they don't cut the bill.
- **Code intelligence (LSP) plugins** for typed languages. Anthropic recommends them over grep-then-read.
  - In a single-repo study of 936 runs (run by the author of one of the tools tested), hard tasks gave grep 0.71 accuracy at $0.42, Serena 0.85 at $0.065, and codegraph 0.93 at $0.036 ([dev.to](https://dev.to/neko1313_4/how-much-does-context-cost-an-ai-coding-agent-grep-vs-graph-vs-lsp-measured-across-936-runs-33m8)).
  - JetBrains' IDE-native search cut cost by 5.6%, with a smaller effect on Claude.
- **Skill authoring rules** (for GroundWork's own skills and as a /shop vetting check), from [Anthropic best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices):
  - SKILL.md under 500 lines.
  - References one level deep.
  - A table of contents on reference files over 100 lines.
  - Scripts are *run*, not read.
  - SkillReducer ([arXiv 2603.29919](https://arxiv.org/html/2603.29919)) compressed skill bodies by 39% and quality went *up* 2.8%.
- **Compaction research:** On SWE-bench Verified, simple observation masking matched or beat LLM summarization and was more than 50% cheaper than no management ([JetBrains Research](https://blog.jetbrains.com/research/2025/12/efficient-context-management/)). Anthropic's context editing cut tokens by 84% in a 100-turn eval. Both work at the harness level, and Claude Code already clears old tool results, so no skill is needed.
- **Be careful with output-trimming hooks** (like the docs' "tail test output" example). Tool output is about 3% of cost, and aggressive compression cut correct SWE-bench patches from 27/40 to 15/40 in arXiv 2607.12161. Trim only redundant output, never diagnostics.

## Watchlist
- **ponytail** (DietrichGebert): JetBrains measured −10.3% cost and −15% code with no quality loss. But the author is anonymous, it writes `~/.config/ponytail`, it never activates on its own, and its scope keeps growing. Pass it to the code-quality bucket.
- **Serena / codegraph MCP:** promising structural code navigation, but only one author-biased study so far.
- **caveman-compress** (for memory files): −33% input on 5 fixtures. No quality claim.

## Rejected
- **caveman:** measured −8.5% output and about 0% net cost. Its own HONEST-NUMBERS page publishes no net saving.
- **rtk:** +7.6% cost at low effort (p=0.004). It's a binary hook. Its self-reported "96M tokens saved" assumes output Claude Code would have truncated anyway.
- **context-mode** (32.5K stars): the reproduction only covers curated test cases. No billed-cost or quality evaluation. It ships an ELv2 MCP server, about 6 hooks, and SQLite under `~/.context-mode`, and makes network fetches.
- **claude-mem:** an always-on worker plus web UI, cloud sync, and chat-app feeds; it spends AI calls of its own. No paired measurement. Fails the safety and scope bar.
- **muratcankoylan/Agent-Skills-for-Context-Engineering:** aimed at people building agent harnesses (KV-cache, masking), not at Claude Code sessions. Its evals test routing, not outcomes, and tessl shows context-compression as unevaluated.
- **neolabhq apply-anthropic-skill-best-practices:** restates Anthropic's doc. Anthropic's own skill-creator already covers it.
- **superpowers dispatching-parallel-agents:** raises total tokens. The catalog's subagent-driven-development already covers delegation.

## Overlaps
- **Handoff and compaction:** mattpocock `handoff` already covers this. Don't add a compaction skill.
- **Delegation:** superpowers `subagent-driven-development` already covers it.
- **benjamin-plus rule 4** ("task's own check = done") reinforces `verification-before-completion` and GroundWork's "run the proof" rule. Its "no unrequested harness" rule is a soft tension with `tdd`: an explicit TDD request wins.
- **ast-grep-outline vs. ast-grep:** outline is cheap navigation, ast-grep is precise search. They complement each other. Neither overlaps `codebase-design` or `improve-codebase-architecture`, which are design skills.
- **claude-md-improver vs. kickoff:** kickoff *writes* CLAUDE.md; the improver *audits* it later. Keep both.
