# GroundWork: notes for AI agents

GroundWork is a Claude Code plugin and its own plugin marketplace. If a user asks you to add, install or set up GroundWork, use the marketplace. Don't clone this repo or copy its files into their project.

## Installing it for a user

Ask the user before installing anything, and install only into Claude Code on their own machine.

In a shell (works in any Claude Code version with plugins):

```bash
claude plugin marketplace add Perc1k/GroundWork
claude plugin install groundwork@perc1k
```

Or inside a Claude Code session:

```
/plugin marketplace add Perc1k/GroundWork
/plugin install groundwork@perc1k
```

On Claude Code 2.1.275 or later, one step also works: `/plugin install groundwork --marketplace Perc1k/GroundWork`.

If the marketplace is already added, skip the first command. Confirm with `claude plugin list`, which should show `groundwork@perc1k` as enabled.

Once installed, the commands are `/groundwork:kickoff` (new project), `/groundwork:retrofit` (existing codebase) and `/groundwork:shop` (pick skills). The `craft` quality bar loads on its own when code is written.

## Which install to recommend

- **Plugin (above):** the default, and the right choice on work or managed machines. Namespaced commands can't clash with a team's own skills; one-step removal from `/plugin`.
- **Clone and bootstrap:** for people who maintain GroundWork or want the extras plugins can't provide: global rules, pinned third-party core skills, the session hook, `newproject`. See "Quick start" in `README.md`. Plugin users who want those extras run `./bootstrap.sh --plugin` from a clone, so skills aren't installed twice.

## Things to check first

- **Work or managed laptops:** the organization may restrict plugin marketplaces or third-party skills. If an install is refused with a message about allowed or known marketplaces, stop and tell the user. Don't work around it.
- **Don't do both installs** without `--plugin`, or every skill appears twice.
- Third-party skills from the catalog are never installed by the plugin itself. `/groundwork:shop` proposes them per project, pinned to a reviewed commit, and installs only after the user approves.

## Working on this repo

If you're changing GroundWork itself, read `CONTRIBUTING.md`. Run `./tests/run.sh` and `claude plugin validate .` before committing. Keep scripts compatible with macOS's stock bash 3.2.
