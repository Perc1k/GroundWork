# Design: the workflow learner

**Status:** v0 built, 2026-12-18 (v0.6.0); v1 and v2 planned · **Evidence:** `research/13-workflow-learning.md`

## The idea

GroundWork learns how you work, notices which parts of your setup you actually use, and keeps looking for better options, so its recommendations get more personal over time. It **recommends**; it never installs, removes or changes anything on its own.

## Principles

- **Opt-in, local, metadata only.** Asked once at the end of kickoff or retrofit. Off unless you say yes. Nothing leaves your machine.
- **Build on Claude Code.** It already ships `/insights`, `/usage`, skill usage reports and its own auto memory. The learner adds a thin layer, not a second memory system.
- **Evidence with a confidence level, never a verdict.** "Helps" is hard to prove on one person's work, so every suggestion says how strong its evidence is.
- **Rare and dismissible.** At most one line a week, never mid-task, and "Never" means never.

## What it records

One background (async) hook writes small event records to `~/.claude/groundwork/events/`, deleted after 30 days:

- Session start and end, length (project names are hashed)
- Which skill ran, and whether you or Claude started it
- Tool name, success, duration; for shell commands only a category (test, build, install, revert) and the exit status
- Two yes/no flags per message: "looks like a correction" and "repeats an earlier ask". The message text itself is discarded immediately.
- File types edited, as counts

**Never stored:** your messages or Claude's replies, tool inputs and outputs, file paths or contents, command lines, environment variables, URLs, or any third-party skill text. It doesn't read Claude Code's session transcripts, which can contain secrets and whose format changes between versions.

## Your profile

`~/.claude/groundwork/profile.md`, plain markdown you can read and edit:

- **How you work** (observed): for example, how often you test first, your main languages
- **Your stack, per project:** each skill, its pinned version, how often it ran in the last 30 days, and what it costs in always-loaded tokens
- **Your preferences** (only you write these)
- **Don't suggest** list

A script recomputes the numbers. A model may only *propose* edits to the profile, as a diff you accept. The profile is never loaded into your sessions automatically, which protects it from being poisoned and keeps it from costing tokens; only `/groundwork:checkup` reads it.

## Checkups

`/groundwork:checkup`, run whenever you like. GroundWork also mentions it at most once every 7 days, as one line at session start, and only after 14 days and 10 sessions of data. If you ignore that line twice, it goes quiet until you run the review yourself.

Evidence comes in three strengths:

1. **Usage (strong):** skills you never use, and what they cost you every turn. Can lead to "consider turning this off".
2. **Friction (weak):** correction and failure rates in sessions with and without a skill, shown with counts, and only once there are 20+ sessions on each side.
3. **Head-to-head test (strong, opt-in):** 3–5 of your own recurring tasks run with and without a skill (`claude plugin eval --ablation with-without`), after showing you the estimated cost. Worth re-running after model updates.

Each review shows at most 3 suggestions: what, why (the evidence from your profile), how strong that evidence is, token cost, and risk. You choose **Try**, **Not now** (snoozed 30 days) or **Never**. Choices go in `recommendations.md`. In an existing project, it asks before evaluating and offers options, never replacements.

## Discovery (later versions)

Weekly, it checks Anthropic's official and community plugin directories, skills.sh security audits, GitHub searches for gaps in your profile, and Claude Code's changelog, since a new built-in feature can replace a third-party skill. Candidates are ranked by fit to a real gap, then trust, audits (any high or critical finding rules it out), maintenance, no bundled scripts, and low token cost. They go through the same read-at-a-pinned-version vetting as everything else. You get a pinned install command to run yourself.

## Versions

- **v0:** opt-in question; the metadata hook; `/groundwork:checkup` with usage evidence and up to 3 suggestions from the existing vetted catalog; Try / Not now / Never.
- **v1:** friction evidence; model-proposed profile edits; weekly discovery.
- **v2:** head-to-head tests on your own tasks.

## Risks and how they're handled

| Risk | Handling |
|---|---|
| Secrets in logs | Metadata only; message text discarded in the hook; secret-shaped strings skipped |
| Memory poisoning (bad text in the profile steering Claude later) | No third-party text stored; profile never auto-loaded; model edits need your approval |
| Nagging | Weekly at most, two-strike quiet mode, Never list |
| False confidence | Confidence label on every suggestion; minimum sample sizes |
| Work laptops | Off unless you opt in; nothing leaves the machine |
