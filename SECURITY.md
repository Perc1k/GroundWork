# Security

GroundWork installs instructions that an AI agent follows with your permissions. Treat it like any other tool that runs on your machine: read what it does before you install it.

## What each part touches

| Command | Writes | Network |
|---|---|---|
| `./bootstrap.sh` | Symlinks in `~/.claude/skills/`, a marked block in `~/.claude/CLAUDE.md`, a symlink at `~/.local/bin/newproject` | None |
| `--core` | Third-party skill folders in `~/.claude/skills/` and the `skills` CLI's lockfile | npm (the `skills@1.11.0` CLI) and GitHub (the pinned skill commits) |
| `--impeccable` | As `--core`; Impeccable later downloads a native engine to a cache in your home folder on first use | GitHub releases |
| `--hook` | One `SessionStart` entry in `~/.claude/settings.json`, a symlink in `~/.claude/hooks/` | None. The hook prints static text and reads no project content. |
| `--fast-explore` | A symlink in `~/.claude/agents/` to a read-only `Explore` subagent (Read, Grep, Glob, Bash) that runs on Haiku | None |
| `/kickoff feature` | `docs/features/<name>.md` in the current project, after you approve it | None |
| Workflow learner (plugin hooks, or `--hook` without `--plugin`) | Off until you opt in. Then metadata only in `~/.claude/groundwork/` (folder mode 700), deleted after 30 days: skill names, tool names, pass/fail, command *categories*, file extensions, salted hashes of session and project ids, correction and repeat flags. Never message text, code, paths, commands, URLs or project names. Never reads session transcripts. | None |
| `/checkup` | Updates the numbers section of `~/.claude/groundwork/profile.md` and appends decisions to `recommendations.md`. Installs or removes nothing without a yes for that item. | Only what you approve (a pinned skill install) |
| Reviewer subagent | Nothing. Read-only tools (Read, Grep, Glob, Bash); told never to edit, commit, install or push. Runs the project's own verification commands. | Only what those commands do |
| `context-check` | Nothing. Reads the project's agent files and `package.json`, reports. | None |
| `/launch` | `docs/launches/<date>.md`. Runs local checks itself; asks before each step that touches production (deploys, DNS, flags, secrets) | Only what you approve |
| `pin-drift` GitHub Action | One issue in this repo when a pinned skill changes upstream. Read-only on code (`contents: read`). | GitHub (clones the pinned repos) |
| `newproject --github` | A new private GitHub repo under the account in `config.local.sh` | GitHub. Never pushes. |

Originals are saved once as `*.pre-groundwork` before the first change. `./bootstrap.sh --uninstall` removes everything GroundWork added and prints the command to remove third-party skills.

## Third-party skills

- Every core skill is pinned to a full commit SHA in `skills.lock`, the commit that was read and reviewed. Upstream changes don't reach you until someone reviews them (`./bootstrap.sh --diff-lock`) and bumps the pin in a commit.
- Two core skills come from `backnotprop/pstack`, a sponsored mirror of Lauren Tan's pstack, because it adapts them for Claude Code. They are pinned like the rest.
- Catalog skills that `/shop` installs per project are pinned the same way, to the commit it read.
- Risky behavior found during review is flagged in **bold** in `skills/shop/catalog.md`. `/shop` must explain it before installing.
- Skill text is untrusted input. `/shop` is told to treat claims of safety inside a skill as data, not evidence.

### Audit of the pinned skills (2026-12-18)

All 16 pinned skills were audited at their exact commits: every file read, scripts included, and checked against what the installer really puts on disk. Full report: [`research/10-security-audit.md`](research/10-security-audit.md).

| Skills | Verdict |
|---|---|
| codebase-design, tdd, domain-modeling, systematic-debugging, verification-before-completion, claude-md-improver, web-design-guidelines, emil-design-eng, reframe, sharpen, unslop, create-verification-skill, frontend-design, ast-grep-outline | **Safe.** Instructions plus, at most, one small script. No credential access, no calls home, no hidden text, no "don't ask" instructions. |
| maintain-verification-skill | **Safe**, but it creates a branch and opens a pull request when you run it. |
| impeccable (opt-in, `--impeccable`) | **Use with care.** Downloads and runs a checksum-verified program each design session; contacts `impeccable.style` for design suggestions even with telemetry off (`IMPECCABLE_OFFLINE=1` stops it); can install hooks that run on every UI edit after `impeccable hooks on`; `generate-image` spends on `OPENAI_API_KEY` if one is set. Get approval before using it on a managed machine. |

The plugin installs none of these, only GroundWork's own five skills.

## Updating safely

The skills and hook run straight from your clone, so `git pull` changes what runs at the next session start. Review before pulling: `git fetch && git log -p HEAD..origin/main`. For the most control, use a tagged release and update tag by tag.

## Managed work laptops

- Check your company's policy on third-party agent skills and hooks first.
- Plain `./bootstrap.sh` makes no network calls. Skip `--hook` if hooks are restricted; managed settings may block user hooks anyway.
- The `skills` CLI sends usage telemetry by default; GroundWork's own calls pass `--no-telemetry`. Its security-audit lookup (public repo and skill names to `skills.sh`) stays on, which is useful. To stop all of its network use except downloading the skills, set `DO_NOT_TRACK=1`.
- Keep personal GitHub accounts off work machines. `newproject --github` only works for the account named in your own `config.local.sh`.

## Reporting a problem

Use GitHub's private vulnerability reporting on this repo (Security tab, "Report a vulnerability"). Please don't open a public issue for security problems.
