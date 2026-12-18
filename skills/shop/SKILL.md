---
name: shop
description: Pick and install the right agent skills for a project. Use when /kickoff reaches its shopping step, when the user types /shop, or asks "what skills should this project use". Reads PROJECT_BRIEF.md, searches the curated catalog, the user's own GitHub repos and public registries, vets each candidate's instructions, and installs an approved loadout into the project.
---

# Shop

Turn the brief into a small, vetted set of skills for this project. Fewer, better skills beat a big pile: every installed skill is a description the agent has to weigh, and overlapping skills fight each other.

## 1. Read the list

Read `PROJECT_BRIEF.md`. If there isn't one, run `kickoff` first, or ask the user for a 3-line summary: what it is, the stack, and the quality bar.

Turn the brief into **needs**, for example "React UI with strong visual design", "test-first core logic", "a Postgres schema", "copy that doesn't sound like AI".

## 2. Check what's already in the pantry

List skills already available: `~/.claude/skills/` (global) and `.claude/skills/` (project). Global skills are already loaded everywhere, so don't reinstall them per project. Note which needs they already cover.

## 3. Shop the aisles, in this order

1. **The curated catalog** in `catalog.md` (next to this file). These were picked and read already. Prefer them.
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

Show the final loadout as a table: skill, source, why, flags. Wait for explicit approval, then:

- Install each into the project: `npx -y skills add <owner/repo> -s <skill> -p -a claude-code -y`. For a skill in the user's own repo, copy its folder into `.claude/skills/`.
- Fill in "Skills for this project" in the project `CLAUDE.md` (one line each: when to use it) and "Skills loadout" in `PROJECT_BRIEF.md`.
- Commit the change with a clear message.
- Report what was installed and where.

Never install anything globally from this skill. The global set belongs to the user's GroundWork repo.

## Re-shopping mid-project

When the project's needs change (new stack piece, new phase like "ship it"), run this again. Remove skills the project no longer needs with `npx skills remove <name>`.
