# Bucket 9: final sweep (project start)

December 18, 2026. One last pass over forums (Reddit, Hacker News), curated "awesome" lists, GitHub and skill registries, looking for anything about starting a project well that the catalog missed. Each finalist's SKILL.md (or setup) was read before deciding.

## Added

| Item | Decision | Why |
|---|---|---|
| Context7 (upstash/context7) | Section 3, as an MCP tool with flags | The most common fix people cite for agents writing outdated framework code. 417K installs as a Claude plugin. Queries go to Upstash's hosted service, so it's flagged and optional. |
| source-driven-development (addyosmani/agent-skills) | Section 1, any stack | Reads versions from lockfiles, fetches and cites the official docs for that version, and treats fetched content as data. Pairs with Context7. |
| Taste Skill (Leonxlnx/taste-skill) | Section 5, flagged | Widely used for anti-slop marketing pages (sponsored by Emil Kowalski's animations.dev and Vercel's OSS program). Installs a Stop hook and does live web searches; v2 is experimental. |
| spec-driven-development, planning-and-task-breakdown, idea-refine (Addy Osmani) | Section 7 alternatives | Strong, but spec-driven-development auto-triggers on new projects and would compete with kickoff. idea-refine's helper script was read; it only creates `docs/ideas/`. |
| GitHub Spec Kit (github/spec-kit) | Section 7, as a workflow | Official GitHub toolkit for spec-driven development. A CLI and a whole workflow, chosen instead of kickoff. |

## Folded into GroundWork instead of installed

- **"Karpathy guidelines"** (forrestchang/andrej-karpathy-skills, about 240K stars). Not written by Karpathy: a community distillation of his notes on agent failure modes. Two rules filled real gaps in `craft`: state assumptions instead of choosing silently, and make surgical changes (mention pre-existing dead code rather than deleting it; no drive-by refactors). The second corrected a rule in `craft` that told the agent to delete dead code it hadn't created. Also added "if it could be half the length, rewrite it".
- **From Addy Osmani's spec-driven-development**, into kickoff: a scope check that splits a bundled idea into a capability map, a "Deferred ideas" list in the brief, and tasks sized to about five files, each with an acceptance check.
- **From idea-refine**, into kickoff: a short divergent pass ("How might we…", 3 to 5 variations) when the idea is still fuzzy.
- **Current docs over memory**, into the global block and `craft`.

## Seen and passed over

- **"I Have ADHD" skill, caveman and other terse-output skills:** output terseness didn't save money in paired tests (`4-token-efficiency.md`).
- **Prompt and skill bundles sold on Gumroad and similar:** no author credibility or evidence.
- **Most "awesome" lists:** useful for discovery, not evidence. Many are sponsored or aggregated.
- **Spec Kit wrapper skills** (several community repos): unofficial wrappers around the official CLI. Use the CLI itself.
- **Forum advice** largely repeats what GroundWork already does: keep `CLAUDE.md` short, put recurring workflows in skills, add a rule when the agent keeps making the same mistake, and use `@AGENTS.md` for multi-agent repos.
