# The context layer

What the agent knows about this project, where each piece lives, and how it stays true. Rationale and sources: `docs/design/context-layer.md` and `research/11` and `research/12` in the GroundWork repo.

## Where things go

| Tier | Loads | Put here | Budget |
|---|---|---|---|
| Always: root `CLAUDE.md` (or `AGENTS.md` imported by a one-line `CLAUDE.md`) | Every message, and again after compaction | Commands; the verification ladder; conventions the code doesn't show; gotchas; pointers to deeper docs **by path**; "Compact instructions"; a docs index if the framework ships version-matched docs | ≤100 lines (200 is the hard limit) |
| By area: `.claude/rules/<area>.md` with `paths:` frontmatter; folder `CLAUDE.md` | First time Claude touches matching files | Conventions for one stack layer or folder (UI, API, database, tests) | ≤150 lines each |
| On demand | When read or invoked | `PROJECT_BRIEF.md`, `DESIGN.md`, `GLOSSARY.md`, `docs/adr/`, `docs/features/`; skills; code through LSP and search | Few model-invoked skills (≤8) |
| Session | Per piece of multi-session work | A feature brief's Progress and Acceptance sections | Short |

## Rules

1. **Only what the code doesn't show.** Every always-loaded line must be something an agent couldn't learn by reading the repo. No architecture tours, no folder-by-folder listings, no generic advice ("write clean code"). Unedited generated context makes agents worse and more expensive.
2. **Point, don't import.** Name deeper docs by path in backticks. `@import` costs the same as pasting the whole file.
3. **Docs index over docs skill.** If the framework ships version-matched docs in the project (for example Next.js puts them in `node_modules/next/dist/docs/` and writes an `AGENTS.md` index), point to them in the always-loaded file. A pointer the agent always sees beats a skill it may never open.
4. **Managed blocks.** GroundWork writes its sections between `<!-- groundwork:<name>:start -->` and `<!-- groundwork:<name>:end -->` (comments cost no tokens) and regenerates only those. Everything outside the markers is the user's.
5. **Never overwrite** an existing `CLAUDE.md` or `AGENTS.md`: propose a diff. With `AGENTS.md`, keep `CLAUDE.md` as `@AGENTS.md` plus Claude-only lines.
6. **Hard rules go in settings or hooks**, not in shouted prose: deny reading `.env`, block force-pushes.
7. **Hooks to avoid:** anything that injects text on every message, or prints `CLAUDE.md` again.

## Navigation

- **Code:** offer the official LSP plugin for the project's main language (`typescript-lsp`, `pyright-lsp`, `gopls-lsp`, `rust-analyzer-lsp` from `claude-plugins-official`), and say it needs that language server installed. Ask first.
- **Library docs:** prefer version-matched local docs. Context7 is optional (catalog flags apply).

## Keep it true

Run `context-check.sh` (next to this file) whenever you set up or change agent context, at the end of a feature, and before a release. It reports stale paths, commands that no longer exist and budget overruns. It changes nothing: propose fixes as a diff and apply them after approval.

Claude Code has its own checks that complement this one. Suggest them to the user; don't start them from inside a GroundWork skill, because they can propose edits of their own:
- `/doctor prompt-audit` (Claude Code 2.1.283 or later) reads instruction files for stale facts, contradictions and dated wording. `context-check.sh` checks facts a script can verify; prompt-audit judges the writing.
- `/skill-doctor` (2.1.261 or later) shows what each loaded skill costs in context and whether it ran.
- `/doctor` (alias `/checkup`) checks the installation, extensions and permissions.
