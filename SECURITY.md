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

## Updating safely

The skills and hook run straight from your clone, so `git pull` changes what runs at the next session start. Review before pulling: `git fetch && git log -p HEAD..origin/main`. For the most control, use a tagged release and update tag by tag.

## Managed work laptops

- Check your company's policy on third-party agent skills and hooks first.
- Plain `./bootstrap.sh` makes no network calls. Skip `--hook` if hooks are restricted; managed settings may block user hooks anyway.
- The `skills` CLI sends anonymous usage telemetry. Turn it off with `npx skills@1.11.0 config set -g telemetry false`.
- Keep personal GitHub accounts off work machines. `newproject --github` only works for the account named in your own `config.local.sh`.

## Reporting a problem

Use GitHub's private vulnerability reporting on this repo (Security tab, "Report a vulnerability"). Please don't open a public issue for security problems.
