---
name: kickoff
description: Starts a brand-new project properly, or plans a large new feature in an existing one. For a new project, interviews the user one question at a time (or takes a plain description), writes PROJECT_BRIEF.md and a project CLAUDE.md, picks a verification depth, loads matching skills through the shop skill, and plans the first working version before any code. For a feature ("/kickoff feature"), writes a feature brief in docs/features/ and gets it approved first. Use when the user wants to start a new project or app, plan a big feature, or says "grill me" about something not yet built. Not for setting up an existing codebase (use retrofit).
argument-hint: "[feature]"
---

# Kickoff

The first hour decides most of a project's quality. Kickoff turns a rough idea into a written, shared understanding, then sets the project up so every later session starts from it. No code until the brief is approved.

## 0. Read the room

- **Feature mode.** If the user asked for `/kickoff feature`, or wants to add a substantial feature to an existing codebase, follow `feature-mode.md` (next to this file) instead of the steps below.
- Look at the folder. If it already holds real code and the user isn't planning a feature, suggest `/retrofit` instead.
- If `PROJECT_BRIEF.md` exists, this isn't a kickoff. Offer to revisit the brief or run `/shop refresh`.

Then offer the two modes in one short message, with grilling as the default:

> **Grill me** (recommended): I ask one question at a time until the plan has no open branches. 10 to 20 minutes.
> **Just describe it**: you write it out, I fill gaps with sensible defaults and only ask about decisions that are expensive to get wrong.

If the first message already describes the project in detail, treat it as the opening answer and grill only the gaps.

## 1. Grill

- **One question at a time**, with the `AskUserQuestion` tool when available: 2 to 4 concrete options, your recommendation first, marked "(Recommended)" with a one-line reason.
- **Always recommend**, so the user can say "yes" and move on.
- **Depth first.** Close one branch (who is it for?) before opening the next. Follow up when an answer opens new questions.
- **Translate as you go.** Reflect everyday words back as the proper term and confirm it: "So that's optimistic UI: the change shows instantly, then syncs. Right?"
- **Challenge gently.** If a choice conflicts with an earlier answer or bloats v1, say so once and offer the smaller option.
- **Show the running decision list** every 5 or so questions.

Cover, skipping anything already settled:

1. **Core idea**: what it is, who it's for, the one job it must do well.
2. **The valuable part**: the single thing that makes it worth building. It gets built first.
3. **v1 scope**: what "done" looks like, and what is out.
4. **Experience**: key flows, interaction feel, visual direction, references.
5. **Stack**: language, framework, data, hosting. Recommend boring, well-documented choices unless the user wants otherwise.
6. **Quality bar**: prototype, portfolio piece, or production. This sets the verification depth in step 4.
7. **Working style**: how much the agent decides alone, commit cadence, always/never rules.

Stop when remaining questions wouldn't change the plan, and say so.

- **Idea still fuzzy?** If the user can't say what the valuable part is, do a short divergent pass first: restate it as one "How might we…" line, offer 3 to 5 genuinely different variations (simpler, inverted, for a different audience), and let them pick before grilling the details.
- **Too big for one project?** If the idea bundles several independently useful capabilities, show a capability map (each capability, what it depends on, build order) and get v1 trimmed to the first one or two.
- **Park, don't drop.** Good ideas that don't fit v1 go in the brief's "Deferred ideas" list, so the user can let go of them.
- **Specialized domain?** If the project lives in a domain with rules a model wouldn't reliably know (insurance, healthcare, finance or legal rules, an in-house process or vocabulary), add a short domain pass before writing the brief. Pin down: the core terms and the words to avoid; how they relate ("a claim belongs to exactly one policy"); the rules that must always or never hold; and two or three edge cases that test those rules. These go in `GLOSSARY.md`. This is a lightweight ontology in plain markdown: grounding matters most where the model's training covers the domain least. Skip it for common app domains.

If `/reframe` or `/sharpen` are installed and the domain is new to the user, offer them in one line before writing the brief (they're slash-only, so the user has to type them).

## 2. Write the brief

Fill `brief-template.md` (next to this file) and save it as `PROJECT_BRIEF.md`. Use the user's words for intent and precise terms for anything technical. Every section gets a real answer or "Not decided: <default we'll use>". Domain terms go in `GLOSSARY.md` (the `domain-modeling` skill keeps it, if installed); the brief links to it.

Show the brief and wait for approval.

## 3. Set up the project

Order matters here: scaffolders refuse non-empty folders.

1. **Scaffold first**, if the stack uses a generator. Generate into a temporary subfolder (for example `npx create-next-app@latest .scaffold --yes`), move its contents up, then delete the subfolder. Never pass `--overwrite` or `--force` to a scaffolder.
2. `git init` if there's no repo yet.
3. **Context layer**, following `context-layer.md` (next to this file). Write `CLAUDE.md` from `claude-project-template.md` with real commands, keeping only what the code doesn't show and staying under 100 lines. If the scaffolder wrote an `AGENTS.md`, keep it and make `CLAUDE.md` `@AGENTS.md` plus Claude-only lines. If the framework ships version-matched docs, point to them under Docs (Next.js: follow the note in `catalog.md`). Offer the LSP plugin for the main language. Then run `context-check.sh` (next to this file) and fix what it finds.
4. UI projects: write `DESIGN.md` at the root (visual direction, tokens, references). Design skills read and write this one file.
5. Make sure one command proves the project works (tests, typecheck, lint). List the commands in `CLAUDE.md`.
6. **Speed setup**, from `speed-setup.md` (next to this file): propose pre-approved safe commands and a format-after-edit hook for this stack, shown as the exact files. Write them only after the user approves, and ask whether they go in the shared `.claude/settings.json` or the personal `.claude/settings.local.json`.
7. First commit: the brief, `CLAUDE.md`, `DESIGN.md`, the speed setup and the scaffold.

Ask before creating a remote repository or pushing.

## 4. Pick the verification depth

Use the ladder in `catalog.md` (next to this file, section 6). The quality bar picks the row:

- **Prototype**: lint, typecheck, one smoke test of the main flow.
- **Portfolio piece**: add unit tests on core logic, an end-to-end test of the main flow, accessibility checks, and error tracking once it's deployed.
- **Production**: add property-based tests where money or parsing is involved, security scanning, load testing, feature flags with staged rollouts, and production-error triage.

For portfolio and production, ask (one question each, with options): where it will be hosted, which feature-flag provider (if any), which error tracker, and whether there's an API spec. The answers decide the deploy, release and post-release rows.

Fill the `## Verification` block in `CLAUDE.md` with one command per stage, ordered cheapest first. Suggest `/create-verification-skill` once the first slice runs, so later sessions run one saved harness instead of re-deriving checks.

## 5. Shop for skills

Run the `shop` skill. During kickoff it takes the stack and needs from the brief, since there's little code yet.

## 6. Plan the first slice

Propose the first vertical slice: the thinnest end-to-end version of "the valuable part" that runs. Break it into 3 to 7 tasks, each with an acceptance check ("done when…"), how it'll be verified, and the files it touches (about five at most; bigger means split it).

## Finish

Summarize: brief written, skills installed, commands available, first slice. Add one line of session habits: `/clear` between unrelated tasks, `/usage` to see where tokens go.

**Workflow learning (offer once).** Run `../checkup/learn.sh status` (relative to this file's folder). Only if it says plain `off` (not `on`, not `off (declined)`), ask one question with `AskUserQuestion`: "Want GroundWork to learn how you work and suggest setup changes over time? Metadata only, on this machine, deleted after 30 days; nothing you type is stored." Options: "Not now" and "Turn it on". On a work or managed machine, recommend "Not now". Then run `learn.sh optin` or `learn.sh decline`.

Then wait for the go-ahead before building.
