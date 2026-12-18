# GroundWork

My foundation for every project. One command starts a new idea, Claude grills me until the plan is solid, writes the brief, shops for the right skills, and only then writes code, to a bar with no slop.

**My project launchpad: every new idea starts with a grilling, gets a written brief, shops for vetted agent skills, and ships code with no slop.**

```
newproject my-idea
```

```
 newproject ──▶ /kickoff ──▶ grill me ──▶ PROJECT_BRIEF.md ──▶ /shop ──▶ CLAUDE.md ──▶ first slice
                  │           (or just     (scope, stack,      (catalog,    (commands,    (built with
                  │            describe)    vocabulary,         my GitHub,   conventions,  /craft, verified
                  │                         decisions)          registries)  loadout)      before "done")
```

## The pieces

| | What it does |
|---|---|
| **`/kickoff`** | Reads the folder, offers *grill me* (default) or *just describe it*, interviews one question at a time with a recommended answer each time, translates my words into proper technical terms, writes `PROJECT_BRIEF.md` and the project `CLAUDE.md`, sets up test and lint commands, and plans the first vertical slice. |
| **`/shop`** | Turns the brief into a loadout of at most 8 skills, searching the curated catalog first, then my own GitHub repos, then public registries. It reads every skill's instructions before proposing it and installs only after I say yes. |
| **`/craft`** | The quality bar: deep modules, honest names, earned abstractions, a slop list, and a polish pass that ends with running the proof. |
| **Catalog** | `skills/shop/catalog.md`: vetted picks from Matt Pocock, Superpowers (Jesse Vincent), pstack (Lauren Tan) and Anthropic, plus which ones overlap. |
| **Global rules** | `CLAUDE.global.md`, installed into `~/.claude/CLAUDE.md` between markers so it never clobbers anything else there. |
| **`newproject`** | Makes the folder, runs `git init`, and opens Claude straight into `/kickoff`. With `--github`, it also creates a private repo, but only if `gh` is signed in as my personal account. |
| **Hook** (optional) | When a session opens in a brand-new folder, Claude offers `/kickoff` on its own. |

## Set up a machine

```bash
git clone https://github.com/Perc1k/GroundWork ~/Developer/GroundWork
cd ~/Developer/GroundWork
./bootstrap.sh --all
```

| Flag | Adds |
|---|---|
| *(none)* | Links my skills, global `CLAUDE.md` block, `newproject` |
| `--core` | The 8 vetted third-party skills, installed globally |
| `--hook` | The session-start hook in `~/.claude/settings.json` (backed up first) |
| `--all` | Both |

Re-run any time. It updates in place and keeps backups (`*.bak`).

Needs: Claude Code, Node.js (for `npx`), and the GitHub CLI (`brew install gh`) for `--github`. Edit `config.sh` for the GitHub account and projects folder.

## The core loadout

Installed globally with `--core`, so every project has them:

| Skill | From | Why it's here |
|---|---|---|
| `tdd` + `codebase-design` | Matt Pocock | Test-first in vertical slices, behind deep, small interfaces |
| `systematic-debugging` | Superpowers | Root cause before fixes. Stops guess-stacking. |
| `verification-before-completion` | Superpowers | No "done" without running the proof |
| `frontend-design` | Anthropic | UI that doesn't look like every other AI app |
| `/reframe` | pstack | Learn the expert words for a domain, then rewrite the ask |
| `/sharpen` | pstack | Make the ask deeper, not bigger |
| `/unslop` | pstack | Cut AI tells from READMEs, copy and docs |

The last three run only when I type them.

## Use it yourself

Fork it, then edit `config.sh` (your GitHub login and projects folder) and the "Talking to me" section of `CLAUDE.global.md`. Third-party skills aren't copied into this repo. `bootstrap.sh --core` installs them from their own authors, under their own licenses.

## Adding a skill

```bash
mkdir skills/<name> && $EDITOR skills/<name>/SKILL.md   # frontmatter: name + description
./bootstrap.sh
```

The description is what Claude matches on, so say exactly when to use it. To add a third-party skill to the catalog, read its `SKILL.md` first and record it in `skills/shop/catalog.md`.

## Rules

- Read a skill before installing it. Skills are standing instructions with my permissions.
- One skill per job. Overlapping skills fight.
- Global set stays small. Everything else is per project, via `/shop`.

## Credits

Core skills by [Matt Pocock](https://github.com/mattpocock/skills), [Jesse Vincent (Superpowers)](https://github.com/obra/superpowers), [Lauren Tan (pstack)](https://github.com/cursor/plugins/tree/main/pstack) and [Anthropic](https://github.com/anthropics/skills). MIT licensed.
