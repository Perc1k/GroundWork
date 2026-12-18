# Bucket 3: Feature mapping, code mapping, context-aware projects

Researched Dec 17 2026. I read every rated skill's SKILL.md from a source clone. Install and star counts come from skills.sh, scores from tessl.io. "Repo last commit" means the date of the latest commit on the repo's main branch.

**Bottom line:** Two skills from proven authors are worth having on almost every project: one keeps CLAUDE.md honest, one keeps a glossary and ADRs current. Both work on big projects that are already in progress. Retrofitting doesn't need a grill. For code mapping, no skill beats Claude Code's built-in `/init`, its Explore subagent, and the official LSP plugins. For feature mapping, nothing clears the bar yet. The best design is on the watchlist.

## Include: core

### 1. claude-md-improver
- **Repo:** anthropics/claude-plugins-official, `plugins/claude-md-management/skills/claude-md-improver`
- **Author:** Anthropic (official plugin marketplace).
- **Evidence:** 17.9K installs. The repo has 50.0K stars. All three skills.sh audits pass (Gen Agent Trust Hub, Socket, Snyk). On tessl it scores 92% quality, and its evals show 92% impact (1.39x).
- **What it does:** Finds every CLAUDE.md in the repo and scores each one out of 100 on six points: commands, architecture, gotchas, concision, currency, and actionability. It prints the report first, then proposes small diffs, each with a one-line reason.
- **Why it's core:** This is the retrofit tool. Open an in-progress project and run it to bring the agent's memory up to date with the code. The plugin also ships `/revise-claude-md`, which saves what this session learned into CLAUDE.md, one line per idea. That covers end-of-session memory upkeep.
- **Trigger:** Auto. The command is slash-only and comes only with the plugin.
- **Dependencies:** None. Its reference files (templates, quality criteria, update guidelines) are in the skill folder.
- **Safety:** It must print the report before any edit, and it edits only after you approve. It writes only CLAUDE.md files. It ships no scripts and runs a read-only `find`.
- **Install:** `npx -y skills add anthropics/claude-plugins-official -s claude-md-improver -a claude-code -y`. For `/revise-claude-md` too, use `/plugin install claude-md-management@claude-plugins-official` instead.

### 2. domain-modeling
- **Repo:** mattpocock/skills, `skills/engineering/domain-modeling`
- **Author:** Matt Pocock (Total TypeScript), already a trusted source in the catalog.
- **Evidence:** 1.1M installs. The repo has 349.5K stars. Two audits pass, but Snyk shows "Fail". The skill has only markdown plus an `openai.yaml` display stub and no scripts, so the failure is probably a false positive. Re-check it.
- **What it does:** Keeps `GLOSSARY.md` and `docs/adr/` current during normal work. It flags terms that clash with the glossary, checks what you say against the code ("your code cancels whole Orders, but you said partial..."), and writes glossary entries as soon as a term is settled. It offers an ADR only when a decision is hard to reverse, surprising, and a real trade-off. ADRs can be one paragraph. Files are created only when there's something to write.
- **Why it's core:** It's the auto-triggered "keep the project's language and decisions current" habit, and it needs no grill. The catalog's `grill-with-docs` is just a wrapper that loads `grilling` and `domain-modeling`. The catalog doesn't list that dependency, so as it stands `grill-with-docs` would break. Fix the catalog.
- **Trigger:** Auto.
- **Dependencies:** None. `GLOSSARY-FORMAT.md` and `ADR-FORMAT.md` are in the skill folder. Optionally run `/setup-matt-pocock-skills` to record where the glossary and ADRs live.
- **Safety:** It writes only GLOSSARY.md and docs/adr/*. No scripts, no network.
- **Install:** `npx -y skills add mattpocock/skills -s domain-modeling -a claude-code -y`

## Include: situational

### 3. agents-md (Sentry)
- **Repo:** getsentry/skills, `skills/agents-md`. Repo last commit Dec 2026.
- **Author:** Sentry's engineering org, whose skills run on Sentry's own production repos.
- **Evidence:** 8.4K installs. The repo has 1.3K stars. All three audits pass.
- **What it does:** Writes the smallest useful AGENTS.md: aim for under 60 lines and never more than 100. It uses file-scoped test and lint commands, and a "External References" table that points to existing docs instead of copying them. Its last step checks that every path and command it lists really exists. It bans intros, slogans, restated linter config, and lists of installed skills.
- **When to use:** A repo also used by Codex, Cursor, or Copilot, where AGENTS.md is the shared file and CLAUDE.md is a symlink to it. Also when an existing CLAUDE.md has grown bloated and needs a rewrite, not small edits.
- **Trigger:** Auto. **Dependencies:** none.
- **Safety:** No scripts. The template it writes includes a "Commit Attribution" section and turns CLAUDE.md into a symlink to AGENTS.md. Both are opinionated; drop either if you don't want it.
- **Install:** `npx -y skills add getsentry/skills -s agents-md -a claude-code -y`

### 4. documentation-and-adrs (Addy Osmani)
- **Repo:** addyosmani/agent-skills, `skills/documentation-and-adrs`. Repo last commit Dec 2 2026.
- **Author:** Addy Osmani, engineering leader on Google Chrome and a well-known author.
- **Evidence:** 94.8K installs. The repo has 125.5K stars. All three audits pass. Tessl gives 85% quality (68 overall, marked "Stale", no evals run).
- **What it does:** Its unique part is a **doc-drift check** using git history. It compares the last commit that touched a doc with the last one that touched its code, and reports "stale", "current", or "can't tell". It handles shallow clones correctly. It also follows existing ADR and changelog conventions instead of adding a second scheme.
- **When to use:** Retrofitting an older repo that already has docs, to find out which of them still match the code. Skip its ADR template if `domain-modeling` already owns `docs/adr`. It defers to the existing convention, so the two coexist.
- **Trigger:** Auto. **Dependencies:** none.
- **Safety:** No scripts. Read-only git commands.
- **Install:** `npx -y skills add addyosmani/agent-skills -s documentation-and-adrs -a claude-code -y`

### 5. repomix-explorer
- **Repo:** yamadashy/repomix, `skills/repomix-explorer`. Repo last commit Dec 2026.
- **Author:** Kazuki Yamada, maintainer of Repomix (30.0K stars).
- **Evidence:** 2.3K installs. Gen Agent Trust Hub and Socket pass; Snyk shows "Warn".
- **What it does:** Packs a whole repo into one file. `--compress` uses tree-sitter to cut about 70% of the tokens. The agent then greps the packed file for structure, entry points, and patterns, ending with a self-check list.
- **When to use:** Mapping **someone else's** repo: a library you depend on, or a reference implementation you want to copy patterns from. Don't use it on your own project, where Read, Grep, and the Explore subagent work better.
- **Trigger:** Auto. Its description tells it to skip local edits and single lookups.
- **Safety:** Runs `npx repomix@latest`, an unpinned npm package that fetches and executes the latest version. Local packs write `repomix-output.xml` into the project root, so tell it to output to /tmp.
- **Install:** `npx -y skills add yamadashy/repomix -s repomix-explorer -a claude-code -y`

### Not a skill, but the real code-mapping win
Anthropic's LSP plugins (`typescript-lsp`, `pyright-lsp`, `gopls-lsp`, `rust-analyzer-lsp`, and others in claude-plugins-official) give Claude go-to-definition, find-references, and live errors. That answers "where does X live" and "who calls this" more accurately than any markdown map. Each one needs its language server installed globally, for example `npm i -g typescript-language-server typescript`. Recommend them in `/shop` by detected stack.

## Watchlist
- **featuring** (oaustegard/claude-skills): the only real feature-mapping skill. It builds `_FEATURES.md` files describing what the code does from the user's side, organized by capability and tied to source symbols, in three passes. The design is excellent, but it has only 111 installs and 429 stars. It assumes Claude.ai's container: paths like `/home/claude/.venv` are hardcoded, and it needs uv and tree-sitter.
- **tree-sitting** (same author): a symbol index (find, refs, source, imports) with exact line ranges. LSP plugins cover most of this.
- **planning-with-files** (OthmanAdi): 51.7K installs and 28.6K stars, the leading "progress notes that survive compaction" skill. But it runs about 9.4K lines of shell, PowerShell, and Python on every prompt, tool call, stop, and compact, and Snyk shows "Warn". No network calls were found. Its `session-catchup.py` can read `~/.claude/projects` when explicitly asked. Too heavy for the bar.
- **wayfinder** (mattpocock): slash-only. A multi-session decision map on the issue tracker for work too big for one session. New; watch adoption.
- **writing-for-agents** (mattpocock): a strong reference for writing CLAUDE.md and skills (pointers, pruning, no-ops). Better suited to GroundWork's own skill-writing than to project loadouts.
- **context-engineering** (addyosmani): good "restartable session boundary" checklist, but mostly explanation that overlaps `handoff`. It also points to a shared reference file in the repo root that a single-skill install may not bring along.

## Rejected
- **cartographer** (kingbootoshi): 256 installs. Gen Agent Trust Hub **Fail**. Tells the agent to ask users to star the repo. Hardcodes Sonnet and 200K-token budgets. Last commit May 2026.
- **mapping-codebases** (oaustegard): deprecated by its author in favor of tree-sitting.
- **codebase-onboarding** (affaan-m/ECC): 9K installs, but it comes from a 328-skill mega-pack. It's generic reconnaissance that writes CLAUDE.md to the root without an approval step. `/init` plus claude-md-improver does the same job better.
- **claude-automation-recommender** (Anthropic): solid and read-only, but it does the same job as GroundWork `/shop`.
- **project-artifact** (Anthropic): a status page for projects with several workstreams. Needs the claude.ai Artifact tool and is about reporting, not agent context.
- **audit-context-building** and **slicing-code-context** (Trail of Bits): excellent, but scoped to security audits. Send them to the security bucket.
- **Session-handoff skills** (softaworks, davila7, and many individual authors): small or unknown authors, and the catalog already has `handoff`. Not read in depth.

## Overlaps
- **claude-md-improver vs agents-md:** improver audits and patches an existing file with approval; agents-md rewrites it minimal-first around AGENTS.md. Use one per repo. Default to improver; use agents-md for repos shared with several agents.
- **domain-modeling vs documentation-and-adrs:** both write ADRs with different templates (one paragraph vs full sections). Let domain-modeling own ADRs and use Addy's only for the drift check. Addy's skill defers to the existing convention.
- **domain-modeling and grill-with-docs:** grill-with-docs needs domain-modeling, and the catalog doesn't show that.
- **/revise-claude-md vs handoff:** revise-claude-md saves durable lessons into CLAUDE.md; handoff writes a throwaway file for the next session. Use both.
- **Retrofit recipe for an in-progress project (no grill):** `/init` (only if there's no CLAUDE.md yet), then claude-md-improver, then domain-modeling installed, then `/revise-claude-md` at the end of each session.
