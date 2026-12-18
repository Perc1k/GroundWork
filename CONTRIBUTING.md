# Contributing

Thanks for helping. GroundWork stays useful by staying small and trustworthy, so every change follows a few rules.

## Proposing a skill for the catalog

1. Hold it to `research/RUBRIC.md`: a proven author, real evidence (not listicles), instructions read in full, safe, maintained within about 6 months, and adding something the catalog lacks.
2. Pin it: `git ls-remote https://github.com/<owner>/<repo> HEAD`, and read that commit.
3. Open a pull request that adds one catalog row with its source, when to use it, trigger (auto or slash) and any **bold** flags, plus a short note in the matching `research/` report saying what you checked.

## Changing a pinned core skill

1. Run `./bootstrap.sh --diff-lock` and read the upstream changes behind the link.
2. Update the SHA in `skills.lock` and add a line to `CHANGELOG.md` saying what changed upstream and why it's safe. Then update that skill's row in `research/10-security-audit.md` (its pin, and anything the new version runs, contacts or writes). The tests fail until the audit names the new pin.

## Changing GroundWork's own skills or scripts

- Keep `SKILL.md` files short (under 500 lines), with specific descriptions that say when to use the skill and when not to.
- Scripts must run on macOS's stock bash 3.2: no associative arrays, `mapfile`, `${var,,}` or `readlink -f`.
- Run `./tests/run.sh` and `shellcheck -x -S warning` on any script you touch. CI runs both on Linux and macOS.
- Add a test for every bug you fix.
- Add a line to `CHANGELOG.md` under Unreleased.

## Personal settings

Never commit personal settings. Use `config.local.sh` and `personal.md`, which git ignores.

## Live test

`./tests/run.sh` checks GroundWork offline. To check it against real Claude Code, run `./scripts/live-test.sh` on a personal machine where Claude Code is signed in (`--quick` for the reviewer and learner only, `--hard` for a subtle bug, prompt injection, a correct change that must pass, time pressure, and retrofit on an existing project). It works in a temp folder with throwaway projects, loads GroundWork from your clone, never touches your projects or `~/.claude`, and caps spending (at most $10 for the full run). It checks that the reviewer catches a planted bug and weakened tests without editing anything, that `craft` runs the review before "done", that kickoff writes no code before approval, and that the learner records skill runs without storing message text. Paste the report it prints into your issue or PR.
