# Workflow learning for GroundWork: research notes (2026-12-18)

## Bottom line

- **Build on what Claude Code already records.** `/insights`, `/skill-doctor`, `/doctor`, `/usage`, the OTel `skill_activated` event and hooks already exist. Don't build a second memory system.
- **Collect only metadata.** GroundWork should add a small, local, opt-in event log written by an async hook: names, success flags and counts. No prompt or tool content.
- **Don't parse transcripts.** Anthropic calls the JSONL format internal and subject to change, and transcripts hold secrets in plaintext.
- **"Is it helping?" is hard to answer.** Paired with/without evals are the only credible test, and they are noisy at small n. So GroundWork should report evidence and confidence, not verdicts.
- **Recommend rarely.** Explain why, and make dismissal permanent. Unsolicited AI help has a measured cost.
- **The profile is an attack surface.** Keep third-party text out of it, and don't auto-load it into sessions.

## 1. What Claude Code records locally

- **Transcripts.** Stored at `~/.claude/projects/<project>/<session-id>.jsonl`. Anthropic says the format "changes between versions" and points to `/export`, `claude -p --resume`, hook `transcript_path` or the Agent SDK instead (https://code.claude.com/docs/en/sessions.md). They are deleted after `cleanupPeriodDays` (default 30) and stored in plaintext, so a credential that a tool reads or prints is written to disk. `history.jsonl` and `stats-cache.json` are kept until you delete them (https://code.claude.com/docs/en/claude-directory.md).
- **`/insights`.** Analyzes up to 200 unseen local sessions for "friction points such as misunderstood requests or buggy code" and writes `~/.claude/usage-data/report.html`. The analysis uses your plan's tokens (https://code.claude.com/docs/en/costs).
- **Usage and cost reports.** `/usage` attributes usage share to skills, plugins and MCP servers. `/plugin` marks a plugin "Not used recently" after 14 days and 10 sessions unused, and `/doctor` recommends disabling unused items (https://code.claude.com/docs/en/plugins/measure.md). `/skill-doctor` flags listed skills that have never been invoked and shows their context cost (https://code.claude.com/docs/en/skills#find-unused-skills).
- **OpenTelemetry.**
  - Enable with `CLAUDE_CODE_ENABLE_TELEMETRY=1`. A `console` exporter is available.
  - Prompts are "Redacted by default". Tool details and tool content are off by default (https://code.claude.com/docs/en/monitoring-usage.md).
  - `skill_activated` carries `invocation_trigger` (`user-slash` / `claude-proactive` / `nested-skill`). Third-party skill names appear as `custom_skill` unless `OTEL_LOG_TOOL_DETAILS=1` (https://code.claude.com/docs/en/monitoring-usage#skill-activated-event).
  - v2.1.352 added `OTEL_LOG_TOOL_NAMES`, which logs skill and plugin names without tool inputs (https://code.claude.com/docs/en/changelog.md).
- **Hooks.**
  - Events include SessionStart, UserPromptSubmit, UserPromptExpansion, PostToolUse, PostToolUseFailure, Stop and SessionEnd. Every event gets `session_id`, `transcript_path` and `cwd` (https://code.claude.com/docs/en/hooks.md).
  - `"async": true` hooks "can't block or control Claude's behavior", which makes them safe for logging (https://code.claude.com/docs/en/hooks#run-hooks-in-the-background).
  - `Skill` is a tool that matchers can name (https://code.claude.com/docs/en/tools-reference). So `PostToolUse` on `Skill` sees skills Claude invokes, and `UserPromptExpansion` sees slash-command invocations.
- **Auto memory (built in).** Claude saves `user`, `feedback`, `project` and `reference` notes per repo, and the first 200 lines or 25KB of `MEMORY.md` load each session. The notes are editable and can be turned off (https://code.claude.com/docs/en/memory.md). As of v2.1.348, it is no longer treated as instructions Claude must follow exactly (changelog).
- **Session-report plugin (Anthropic).** Reads `~/.claude/projects` transcripts and produces an HTML report on tokens, cache, subagents, skills and expensive prompts (https://claude.com/marketplace/plugins/session-report). Its analyzer outputs a `by_skill` section (https://www.skills.sh/anthropics/claude-plugins-official/session-report).

## 2. Prior art

- **claude-mem.** Hooks feed an "observer" model that writes observations to SQLite/Chroma, and an index is injected at SessionStart. Reported problems: session text goes to the observer's provider, telemetry is on by default, cloud sync uploads prompts, it performs badly at scale, and first-request tokens rose from 7,470 to 12,701. Source: a competitor's review, so expect bias (https://hindsight.ai/articles/claude-mem).
- **GitHub Copilot memory.**
  - Memories carry code citations and are verified against the current branch before use. Memories confirmed by use are re-stored, which refreshes their timestamp.
  - Memory is scoped to the repo and off by default.
  - A/B results: PR merge rate went from 83% to 90%. When seeded with contradictory memories, agents "consistently verified citations… and updated incorrect memories" (https://blog.github.com/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/).
- **Cursor.** Memories shipped as a per-project beta in 1.0 (https://cursor.com/en-US/changelog/1-0). They were "intentionally removed starting from version 2.1.x" with an export-to-Rules path (https://forum.cursor.com/t/are-my-memories-gone/144057/3.md). That post is by forum user deanrie. A different thread identifies Dean Rie as Cursor staff (https://forum.cursor.com/t/custom-modes-and-memories-gone-in-2-1/143744/2). The reason for removal is **unverified**.
- **Windsurf.** Cascade auto-generates memories scoped to the workspace, and they cost no credits. Users write Rules; those are capped at 6,000 characters per file (https://docs.windsurf.com/windsurf/memories).
- **Letta, Mem0, Reflexion.** Letta runs background memory rewrites, and its docs advise running them rarely because of token cost (https://docs.letta.com/guides/agents/architectures/sleeptime/index.md). Mem0 extracts memories instead of keeping full context (https://arxiv.org/abs/2504.19413). Reflexion stores self-reflections for later attempts (https://arxiv.org/abs/2303.11366).
- **Optimizing skills automatically.** JetBrains optimized SKILLs with GEPA and gained +4.9pp, which was not significant. Some optimized skills hurt: they asserted stale APIs, and "scores that rated the document" rose while the agent didn't improve. That is Goodhart in practice (https://arxiv.org/pdf/2609.12742).
- **Anthropic's guidance.** Aim for "the smallest possible set of high-signal tokens" (https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).

**Lesson:** the systems that worked (Copilot) verify memories against ground truth and stay narrow. The broad, auto-captured ones (Cursor, claude-mem) ran into trust, cost or privacy problems.

## 3. Is a skill helping this person?

- **Usage.** Invocation counts, user-invoked versus Claude-invoked share, and never-invoked skills, from `/skill-doctor`, OTel, or hooks. Reliable, but it shows usage, not value.
- **Cost.**
  - `claude plugin details` shows the always-on token cost a plugin adds to every session. The official marketplace highlights plugins at 2,000 tokens or more (https://code.claude.com/docs/en/plugins/measure.md).
  - Generated AGENTS.md files raised cost 20–23% with no gain in resolution rate (cited in https://arxiv.org/pdf/2609.12742).
- **Friction proxies.** Correction phrasing, tool failures, re-asks, reverts, test failures. Cheap to collect, but they are confounded by task difficulty. *No source validates these as measures of whether a skill helps; treat them as a heuristic.*
- **Paired evals.** `claude plugin eval` runs each case with and without the plugin (3 runs per arm by default) and reports the difference Δ (https://code.claude.com/docs/en/plugin-evals.md). Tessl uses the same design (https://tessl.io/blog/introducing-task-evals-measure-whether-your-skills-actually-work/). NVIDIA's ACES found static scores don't predict live gains (ρ≈−0.02) and recommends re-evaluating after model updates (https://arxiv.org/pdf/2608.20614).
- **Pitfalls: noise and small n.** In JetBrains' ponytail test, a 10-task smoke run gave the opposite answer to the 80-task run, and the full study cost $246 (https://blog.jetbrains.com/ai/2026/07/ponytail-skill-claude-tested/). "benjamin-plus" paired tests: **not found; unverified.**

## 4. Discovering new skills safely

- **Sources.** In `claude-community`, Claude Code refuses to install a commit other than the one the catalog pins (https://code.claude.com/docs/en/plugins/security#marketplace-tiers). Marketplaces can be pinned with `ref` set to a full SHA, and plugin entries with `sha` (https://code.claude.com/docs/en/plugins/marketplace-reference). skills.sh shows audits from Gen, Socket and Snyk, and they disagree: one skill is "Safe" from Gen and "Critical" from Snyk (https://skills.sh/audits).
- **Risk data.** Snyk found 13.4% of 3,984 skills had a Critical issue and confirmed 76 malicious ones; some re-download their own instructions at runtime, which bypasses review (https://research.snyk.io/blog/agent-skills-threat-landscape/). Another study found 26.1% of 31,132 skills had a vulnerability, and skills bundling scripts were 2.12× more likely to (https://arxiv.org/html/2601.10338v1).

## 5. Recommendation UX

- **Claude Code's own throttle.** A plugin is suggested at most once every three sessions, the session-start notice stops after two showings, and nothing repeats once the plugin is installed (https://code.claude.com/docs/en/plugins/relevance). The CLI-hint dialog offers "No, and don't show… again" (https://code.claude.com/docs/en/plugins/cli-hints).
- **Horvitz's mixed-initiative principles.** Time services to the user's attention, minimize the cost of poor guesses, allow efficient dismissal, and do less when unsure (https://www.erichorvitz.com/chi99horvitz.pdf).
- **Interruption research.** Interruptions raised stress (6.92 → 9.46) (https://interruptions.net/literature/Mark-CHI08.pdf). Anticipatory AI help raised self-threat and lowered adoption, and offering help first did not reduce that threat (https://arxiv.org/pdf/2509.09309).
- **Batching precedent.** Dependabot batches and groups updates on a schedule (https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference).

## 6. Privacy and security

- **Secrets.** Transcripts, `history.jsonl` and the paste cache can hold secrets in plaintext (https://code.claude.com/docs/en/claude-directory.md).
- **Memory poisoning.** A single malicious memory write has a long-term effect, agents that write memory more aggressively are more exploitable, and prompt-injection defenses don't fully cover it (https://arxiv.org/abs/2606.04329). Trust-score defenses were brittle across models; one run accepted 54 poisoned entries (https://arxiv.org/html/2601.05504v1).
- **Data leaving the machine.** claude-mem's observer and cloud sync send content off the machine (review above).

## Proposed design for GroundWork

**Principles.** Opt-in, local only, metadata over content. GroundWork recommends and never changes anything itself. It respects the stack the user already has: when added to an existing project, it first asks whether to evaluate, then offers options, not replacements.

**Signals.** One async plugin hook script (`hooks/observe`) appends JSONL to `~/.claude/groundwork/events/`:

| Event | Stored fields |
|---|---|
| SessionStart / SessionEnd | timestamp, salted session and project hashes, end reason, duration |
| PostToolUse `Skill` + UserPromptExpansion | skill name, trigger (user / Claude) |
| PostToolUse / PostToolUseFailure | tool name, success, duration; for Bash, only an allowlisted command *category* (test, build, git-revert, install) and exit status |
| UserPromptSubmit | booleans `looks_like_correction` and `repeat_of_prior`, computed locally; the text is discarded |
| Edit/Write | file extension and count only |

Raw events are deleted after 30 days, matching the `cleanupPeriodDays` default. GroundWork does not parse transcripts. For a qualitative pass, the user can choose to share their `/insights` report.

**Never stored:** prompt or response text, tool inputs and outputs, file paths or contents, command strings, env vars, URLs, or third-party SKILL.md text. GroundWork skips any field that matches a secret pattern.

**Profile.** `~/.claude/groundwork/profile.md` is markdown with YAML frontmatter (`opted_in`, `last_review`) and four sections:
- **Observed workflow:** for example, test-first share and top languages.
- **Stack per project:** skill, pinned SHA, install date, invocations over 30 days, always-on tokens.
- **Stated preferences:** written only by the user.
- **Do-not-suggest list.**

A deterministic script rebuilds the numbers. An LLM may only propose edits, as a diff the user accepts. The profile is never auto-loaded into sessions; only `/groundwork:review` reads it. A separate ledger, `recommendations.md`, records id, status (open / accepted / never / snoozed-until) and reason.

**Cadence.** Aggregation runs at SessionEnd. At most every 7 days, SessionStart shows one line: `GroundWork: 2 suggestions · /groundwork:review`. If it is ignored twice, it goes quiet until the user runs the review. Nothing is shown before 14 days and 10 sessions of data, and nothing ever appears mid-task.

**Evaluation, labeled by confidence.**
1. **Usage (high).** Unused or rarely used skills and their always-on tokens, using `/skill-doctor` and `/doctor` where they apply. May lead to "consider disabling".
2. **Friction correlation (low).** Correction and failure rates in sessions with and without the skill. Shown with counts and n, and only at n of 20 or more per arm. GroundWork never claims a skill "helps".
3. **Paired eval (user-started).** 3–5 cases drawn from the user's recurring task types, run with `claude plugin eval --ablation with-without --runs 3` after showing the estimated cost. Re-run after model updates.

**Discovery.**
- Weekly, read the `claude-plugins-official` and `claude-community` checkouts, skills.sh audits and installs, GitHub search for the profile's gaps, and `~/.claude/cache/changelog.md` (a new built-in can replace a third-party skill).
- Rank by: fit to an observed gap; trust tier; audits (any High/Critical excludes the skill); recent maintenance; no bundled scripts or remote instruction fetches; low always-on tokens; installs.
- Run the existing read-at-pinned-commit vetting on candidates.
- Output a SHA-pinned install command for the user to run. GroundWork never installs anything.

**Presentation.** At most 3 items per digest. Each gives: what, why (profile evidence, e.g. "manual test runs in 14 of 20 sessions"), evidence strength, token cost, and risk (tier and audits). Actions: **Try**, **Not now** (snooze 30 days), **Never**.

**Smallest useful v0.**
1. An opt-in question at the end of kickoff.
2. The metadata-only `observe` hook.
3. `/groundwork:review`: aggregates 30 days of events, lists unused skills with their token cost, and makes at most 3 suggestions from GroundWork's existing vetted catalog, each with why and evidence.
4. The ledger with Never and Snooze.

Defer web discovery, LLM profile edits and paired evals to v1 and v2, once v0 shows people act on its suggestions.
