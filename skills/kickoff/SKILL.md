---
name: kickoff
description: Start a new project properly. Use when the user types /kickoff, says "new project", "let's start something", or "grill me" about something not yet built, or when a session opens in an empty or brand-new repo. Interviews the user (or takes a plain description if they'd rather skip), writes PROJECT_BRIEF.md and a project CLAUDE.md, then loads the right skills with /shop before any code is written.
---

# Kickoff

The first hour of a project decides most of its quality. Kickoff turns a rough idea into a shared, written understanding, then sets up the project so every later session starts from it. No code until the brief is approved.

## 0. Read the room

Before asking anything:

- Look at the working directory. Is it empty, a fresh scaffold, or an existing codebase? If code exists, read the README, package manifest and top-level structure first. Never ask a question the repo already answers.
- If `PROJECT_BRIEF.md` already exists, this isn't a kickoff. Offer to revisit the brief or run `/shop` instead.

Then offer the two modes in one short message, with grilling as the default:

> **Grill me** (recommended): I interview you one question at a time until the plan has no open branches. 10 to 20 minutes.
> **Just describe it**: you write it out, I fill the gaps from sensible defaults, and I only ask about decisions that are expensive to get wrong.

If the user already described the project in detail in their first message, treat that as their opening answer and go straight to grilling the gaps.

## 1. Grill

Rules for the interview:

- **One question at a time.** Use the ask-question tool when it exists, with 2 to 4 concrete options. Put your recommended answer first and mark it "(Recommended)", with a one-line reason.
- **Always recommend.** Every question carries your best guess, so the user can answer "yes" and move on. Grilling should feel fast.
- **Depth first.** Walk the decision tree. Close one branch (for example, "who is the user?") before opening the next, and follow up when an answer opens new questions.
- **Translate as you go.** When the user describes something in everyday words, reflect it back with the proper technical term and confirm it: "So that's optimistic UI: the change shows instantly, then syncs. Right?" This is the vocabulary pass. It's what turns rambling into precise prompts.
- **Challenge gently.** If a choice conflicts with an earlier answer, or makes v1 much bigger, say so once and offer the smaller option.
- **Keep a running decision log** (short bullets) and show it every 5 or so questions so the user can correct course.

Branches to cover, in roughly this order. Skip any the user or repo has already settled:

1. **Core idea**: what it is, who it's for, the one job it must do well.
2. **The fun or valuable part**: the single thing that makes it worth building. That gets built first.
3. **v1 scope**: what "done" looks like, and what is explicitly out.
4. **Experience**: key screens or flows, interaction feel, visual direction, references the user likes.
5. **Stack**: language, framework, data, hosting. Recommend boring, well-documented choices unless the user wants otherwise.
6. **Quality bar**: prototype, portfolio piece, or production. Tests? Accessibility? Performance targets?
7. **Working style**: how much the agent decides alone, commit cadence, anything to always or never do.

Stop when the remaining questions wouldn't change the plan. Say so explicitly: "I've got enough. Here's the brief."

## 2. Offer the sharpening skills

`/reframe` and `/sharpen` are slash-only skills, so you can't run them yourself. If they're installed (check `~/.claude/skills/` and `.claude/skills/`), and the project lives in a field the user is new to, suggest them in one line:

> Want to run `/reframe` on this before I write the brief? It'll teach the expert terms for this domain and rewrite the idea with them.

If the user runs them, fold the new terms into the brief.

## 3. Write the brief

Fill `brief-template.md` (next to this file) and save it as `PROJECT_BRIEF.md` in the project root. Use the user's own words for intent, and the precise terms for anything technical. Every section gets a real answer or an explicit "Not decided: <default we'll use>".

Show it and ask for corrections. Don't move on until the user approves it.

## 4. Shop for skills

Run the `shop` skill with the brief as its shopping list. It proposes a small loadout, vets it, and installs it into the project after approval.

## 5. Set up the project

- Write the project's `CLAUDE.md` from `claude-project-template.md` (next to this file). Fill in the stack, commands, conventions and the skills loadout. Keep it under about 80 lines, because it loads every session.
- Make sure the project has a way to **prove things work**: a test runner, a typecheck or lint command, and a dev server command. If the stack has none yet, set them up as part of the first slice, and list the exact commands in `CLAUDE.md`.
- Next.js: don't install a Next skill. Use the version-matched agent docs Next generates (`next dev` on 16.3+, or `npx @next/codemod@canary agents-md` on older versions, after asking).
- UI projects: create `DESIGN.md` at the repo root (visual direction, tokens, references from the brief). The design skills read and write this one file.
- Typed languages: suggest the matching LSP plugin from claude-plugins-official (for example `typescript-lsp`) so the agent can jump to definitions instead of reading whole files.
- If there's no git repo, run `git init` and make the first commit with the brief and `CLAUDE.md`.
- Ask before creating a remote repository or pushing anywhere.

## 6. Plan the first slice

Propose the first **vertical slice**: the thinnest end-to-end version of "the fun part" that runs. List 3 to 7 steps, each with how it'll be verified. Wait for a go-ahead, then build it following the `craft` skill.

## Finish

End with a short summary: brief written, skills installed, commands available, and the first slice. Then stop and wait.
