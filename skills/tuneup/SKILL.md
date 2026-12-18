---
name: tuneup
description: Reviews how the user actually works with Claude Code, from local metadata GroundWork records with their permission, and suggests at most three changes to their setup, each with its evidence and how strong it is. Also turns workflow learning on or off. Use for /tuneup or when the user asks to review, tune or personalize their setup or skills.
disable-model-invocation: true
---

# Tuneup

Personalize the user's setup from how they really work. You **recommend**; you never install, remove or change anything without a yes for that specific thing. `learn.sh` (next to this file) does the recording and counting; you read its output and talk to the user.

## 1. Is learning on?

Run `<this folder>/learn.sh status`.

**Off:** explain in a few lines, then ask with `AskUserQuestion` (options: "Turn it on", "Not now"):

> GroundWork can learn how you work and suggest changes to your setup. It records metadata only, on this machine: which skills ran, whether commands passed, file types edited, and whether a message *looked like* a correction. It never stores what you type, your code, file paths or commands, and deletes everything after 30 days. Suggestions come at most weekly, and you can turn it off any time.

- On a work or managed machine, mention their organization may have rules about local logging, and recommend "Not now" unless they're sure.
- "Turn it on": run `learn.sh optin`. Say the first tuneup is useful after a couple of weeks. Stop here.
- "Not now": run `learn.sh decline`. Stop here.

**On, but under 14 days or 10 sessions of data** (`status` shows it): show what's recorded so far and say when a tuneup will have enough to go on. Stop here unless they want suggestions anyway, and then label everything weak.

## 2. Read the evidence

1. Run `learn.sh profile "$PWD"`, then read the profile it names: the observed section, plus the user's own **My preferences** and **Don't suggest** sections. Never edit those two.
2. Token figures in the profile are estimates. If the user has run Claude Code's `/skill-doctor` (2.1.261 or later), its per-skill context cost and use counts are exact: prefer them, and suggest running it when a suggestion rests on a skill's cost.
3. The observed section ends with earlier decisions. Skip anything marked `never`, and anything snoozed until a date that hasn't passed.

## 3. Pick at most three suggestions

Only from `catalog.md` (next to this file), using its flags and the pinned versions. Each needs a reason drawn from the numbers, and an honest strength:

| Evidence | Strength | Example |
|---|---|---|
| A skill hasn't run in 30 days and costs always-on tokens | **Strong** | "emil-design-eng ran 0 times in 30 days; about 40 tokens every message. Consider turning it off." |
| A clear, repeated pattern with a catalog match | **Medium** | "9 of 14 test runs failed and no debugging skill is installed: systematic-debugging." |
| A pattern on fewer than 20 sessions, or a correlation | **Weak** | "Corrections are higher in sessions without tdd (n=12): weak, worth watching." |

Good places to look: unused skills; failing test or build runs with no debugging or verification skill; frequent reverts (suggest smaller tasks or `/kickoff feature` for big asks); many corrections early in a session (suggest the grilling for big asks); lots of UI file edits with no design skills; a project with no proof loop.

Rules:
- Respect **Don't suggest**, **My preferences**, and the project's existing choices. For anything already in use, offer options with tradeoffs, "keep what you have" among them. Never present a replacement as the default.
- Never claim a skill "helps". Say what the numbers show and how many sessions they rest on.
- Prefer turning things off and small habit changes over adding more. Fewer, better skills is the goal.
- Fewer than three good suggestions? Show fewer. None? Say the setup looks right for how they work.

## 4. Present and decide

For each suggestion: **what**, **why** (the numbers), **strength**, **cost** (always-on tokens, setup), and **risk** (catalog flags; `research/10-security-audit.md` for pinned skills). Then one `AskUserQuestion` per suggestion with the options **Try**, **Not now** and **Never**.

Record each answer: `learn.sh record <short-id> try|snooze|never`.

**Try:**
- Adding a skill: follow the shop skill's install steps (pinned commit, approval, project-level).
- Turning one off: name the exact command (for example `npx -y skills@1.11.0 remove <name> -g -a claude-code --no-telemetry`) and run it only after a yes for that skill.
- A habit change: explain it in a sentence, and offer to add one line to the project's `CLAUDE.md` if it should stick.

## 5. Finish

Run `learn.sh checked`. Summarize what was decided in a line or two. Mention `learn.sh optout` turns learning off and deletes the recorded events.

This is GroundWork's tuneup, not Claude Code's `/doctor` (alias `/checkup`), which checks the installation and extensions. If the user's problem is a broken install, an MCP server that won't connect, or permissions, point them there.

## Never

- Store or quote the user's messages, code, paths or commands.
- Load the profile into other sessions, or copy third-party text into it.
- Install, remove or change anything without a yes for that specific item.
