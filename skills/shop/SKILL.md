---
name: shop
description: Pick and install the right agent skills for a project. Use when /kickoff or /retrofit reaches its shopping step, when the user types /shop or "/shop refresh", or asks "what skills should this project use" or "what am I missing". Reads the brief or the codebase, picks by bucket and stack from the curated catalog, the user's own GitHub repos and public registries, vets each candidate's instructions, and installs an approved loadout into the project.
---

# Shop

Turn the brief into a small, vetted set of skills for this project. Fewer, better skills beat a big pile: every installed skill is a description the agent has to weigh, and overlapping skills fight each other.

## 1. Read the list

Read `PROJECT_BRIEF.md`. If there isn't one (an existing project, or `/retrofit` sent you here), read the codebase instead: manifests, lockfiles, config files and `CLAUDE.md`. Ask for a summary only if the code can't tell you.

Detect the **stack** (languages, frameworks, database, ORM, auth, payments, hosting, UI kit, Figma) from the files, not guesses. Then turn the brief or summary into **needs**, sorted into the catalog's buckets:

1. Code craft for this stack
2. Architecture and backend
3. Mapping and context
4. Token efficiency
5. Design systems and frontend
6. Validation loops

For example: "React UI with strong visual design" (5), "Postgres schema on Supabase" (2), "pricing math that must be right" (6), "big repo, hard to navigate" (3, 4).

## 2. Check what's already in the pantry

List skills already available: `~/.claude/skills/` (global) and `.claude/skills/` (project). Global skills are already loaded everywhere, so don't reinstall them per project. Note which needs they already cover.

## 3. Shop the aisles, in this order

1. **The curated catalog** in `catalog.md` (next to this file), organized by those buckets. Every entry was read and vetted. Prefer them, and respect each entry's flags and "pick one per job" rules. For the full evidence and rejected alternatives, read the matching report in the GroundWork repo's `research/` folder (resolve the real path with `readlink -f` on this skill folder).
2. **The user's own GitHub.** Run `gh repo list --limit 100` and look for repos with skill folders (`.claude/skills/`, `skills/*/SKILL.md`). The user's own patterns from past projects are often the best fit. Read them with `gh api` or `gh repo clone` into a temporary folder.
3. **Public registries**, only for needs that 1 and 2 don't cover. Use `npx -y skills find <query>`, or search skills.sh. Prefer skills with high install counts, passed security audits and an active upstream repo.

## 4. Match

Pick a loadout of **at most 8 project skills**, on top of the globals. For each pick, one line: the need it covers and why this skill beats the alternatives. Pick one skill per job, never two that do the same thing (for example, one TDD skill, not two).

Also list what you considered and rejected, one line each, so the user can overrule you.

## 5. Vet

For every skill not already in the catalog's "read" list:

- Read the full `SKILL.md` and skim any companion files it references. A skill is a set of standing instructions the agent follows with the user's permissions.
- Flag anything that runs shell commands beyond the project's own tooling, uses the network, reads or writes outside the project, touches credentials or keychains, installs other things, or tells the agent to skip confirmations.
- Check dependencies: skills that call other skills need those installed too.
- Check how it's triggered. Skills with `disable-model-invocation: true` only run when the user types them, so the project `CLAUDE.md` must tell the user when to type them.
- Never propose a skill whose instructions you haven't read.

## 6. Checkout (needs the user's yes)

Show the final loadout as a table: bucket, skill, source, why, flags. Any skill with a **bold flag** in the catalog gets its risk spelled out in plain words. Non-skill recommendations (LSP plugins, lean mode, the Next.js agent docs) go in a separate short list. Wait for explicit approval, then:

- Install each into the project: `npx -y skills add <owner/repo> -s <skill> -p -a claude-code -y`. For a skill in the user's own repo, copy its folder into `.claude/skills/`.
- Fill in "Skills for this project" in the project `CLAUDE.md` (one line each: when to use it) and "Skills loadout" in `PROJECT_BRIEF.md`.
- Commit the change with a clear message.
- Report what was installed and where.

Never install anything globally from this skill. The global set belongs to the user's GroundWork repo.

## /shop refresh

For a project that already shopped: compare its installed skills (`.claude/skills/`, the "Skills loadout" in `PROJECT_BRIEF.md`) against the current catalog and the current stack. Propose only what changed: new catalog entries that fit, skills that now have a better replacement, and skills the project no longer needs (remove with `npx skills remove <name>`). Same approval rule.

Also run it when the project's needs change: a new stack piece, or a new phase like "ship it".
