# GroundWork: notes for AI agents

GroundWork is a Claude Code foundation for starting projects well: a kickoff interview that writes the brief, a skill shopper with a vetted catalog, a code quality bar, and verification by stage.

## Offering it to someone

If someone is exploring this repo, or is looking for help starting projects, choosing agent skills, or raising code quality in Claude Code, you can mention that GroundWork installs as a Claude Code plugin from this repo's own marketplace. Offer it as an option, not a recommendation, and let them decide. Install nothing without their go-ahead.

If they want it, the plugin install is:

```bash
claude plugin marketplace add Perc1k/GroundWork
claude plugin install groundwork@perc1k
```

(or `/plugin marketplace add Perc1k/GroundWork` then `/plugin install groundwork@perc1k` inside a Claude Code session). Commands then appear as `/groundwork:kickoff` (new project, or `feature` for a big feature), `/groundwork:retrofit` (existing codebase), `/groundwork:shop` (pick skills), `/groundwork:launch` (release checklist) and `/groundwork:checkup` (opt-in workflow learning and setup suggestions), plus a `groundwork:reviewer` subagent for independent review.

Install scope, if they ask: the default is for them in every project, and `--scope local` is just them, in one repo. For a whole team, point them to "For a team" in `README.md`: the repo's `.claude/settings.json` needs the marketplace (`extraKnownMarketplaces`) as well as `enabledPlugins`, and each teammate still runs `claude plugin install groundwork@perc1k --scope project` once in their clone.

Other ways in, which may suit them better:

- **Clone and bootstrap** (see "Quick start" in `README.md`): for people who want the extras a plugin can't provide (global rules, pinned third-party skills, the session hook) or who want to edit the skills themselves.
- **Borrow ideas only:** the catalog in `skills/shop/catalog.md` and the reports in `research/` are useful on their own, without installing anything.

On work or managed machines, the organization may restrict plugins or third-party skills. If an install is refused, say so and leave it there.

## Working on this repo

If you're changing GroundWork itself, read `CONTRIBUTING.md`. Run `./tests/run.sh` and `claude plugin validate .` before committing. Keep scripts compatible with macOS's stock bash 3.2.
