# Skill catalog

Curated skills, grouped by job. **Read** means the SKILL.md was read and checked for risky instructions before it went on this list (December 2026). Re-read before installing if the upstream repo has changed a lot since.

Trigger: **auto** means the agent can load it when relevant. **slash** means it only runs when you type it (`disable-model-invocation: true`).

## Global core (installed by `bootstrap.sh --core`)

| Skill | Source | Job | Trigger | Read | Notes |
|---|---|---|---|---|---|
| kickoff | this repo | Project start: grill, brief, shop, setup | auto | yes | |
| shop | this repo | Pick, vet and install project skills | auto | yes | |
| craft | this repo | Code quality bar and polish pass | auto | yes | |
| tdd | mattpocock/skills | Red-green-refactor, one vertical slice at a time | auto | yes | Needs `codebase-design`. Agrees test seams with you first. |
| codebase-design | mattpocock/skills | Deep modules, seams, testable interfaces | auto | yes | Shared vocabulary that `tdd` depends on. |
| systematic-debugging | obra/superpowers | Root cause before fixes, four phases | auto | yes | Example commands mention macOS keychain tools, as illustration only. Ships `find-polluter.sh`, which only runs the project's own `npm test` per file. |
| verification-before-completion | obra/superpowers | No "done" without running the proof | auto | yes | |
| reframe | backnotprop/pstack (Lauren Tan) | Learn the expert words, rewrite the ask | slash | yes | Opens web links to confirm terms. |
| sharpen | backnotprop/pstack (Lauren Tan) | Make the task deeper, not bigger | slash | yes | |
| unslop | backnotprop/pstack (Lauren Tan) | Cut AI tells from writing (READMEs, copy, docs) | slash | yes | Prose only, not code. |
| frontend-design | anthropics/skills | Distinctive visual design, no templated AI look | auto | yes | |

## Situational (install per project with /shop)

| Skill | Source | Use when | Trigger | Read |
|---|---|---|---|---|
| code-review | mattpocock/skills | You want a structured review of a diff before merging | auto | no |
| improve-codebase-architecture | mattpocock/skills | An existing codebase feels tangled | slash | no |
| diagnosing-bugs | mattpocock/skills | Hard bugs and performance regressions | auto | no |
| prototype | mattpocock/skills | Answering a design question with a throwaway build | auto | no |
| handoff | mattpocock/skills | Long sessions you want to continue fresh | slash | no |
| grill-with-docs | mattpocock/skills | Larger projects that need a glossary and ADRs | slash | no |
| writing-plans | obra/superpowers | Multi-day features that need a written plan | auto | no |
| subagent-driven-development | obra/superpowers | Executing a plan with parallel agents and review | auto | no |
| using-git-worktrees | obra/superpowers | Running several agents on one repo at once | auto | no |
| poteto-mode | cursor/plugins pstack | Lauren Tan's full routed workflow, for serious builds | slash | no |
| webapp-testing | anthropics/skills | Testing a web UI in a real browser | auto | no |

## Whole packs (instead of individual skills)

Install a whole pack only if you want its full workflow. Packs overlap with each other and with the core above.

- **Superpowers** (obra): `/plugin install superpowers@claude-plugins-official`. It adds a session-start hook.
- **Matt Pocock's skills**: `/plugin install mattpocock-skills@claude-plugins-official`, then `/setup-matt-pocock-skills` in each repo.
- **pstack for Claude Code** (community port): `/plugin marketplace add michael-denyer/pstack-claude`, then `/plugin install pstack@pstack-claude`.

## Overlaps: pick one

- TDD: `tdd` (mattpocock, lighter) or superpowers `test-driven-development` (strict: deletes code written before tests).
- Interview: `kickoff` (this repo) or mattpocock `grill-me`. Kickoff already does the grilling.
- Debugging: `systematic-debugging` or mattpocock `diagnosing-bugs`.
