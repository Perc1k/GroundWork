# GroundWork

My foundation for every project. One command starts a new idea, Claude grills me until the plan is solid, writes the brief, shops for the right skills, and only then writes code, to a bar with no slop.

```
newproject my-idea
```

```
 newproject ──▶ /kickoff ──▶ grill me ──▶ PROJECT_BRIEF.md ──▶ /shop ──▶ CLAUDE.md ──▶ first slice
                  │           (or just     (scope, stack,      (6 buckets,  (commands,    (built with
                  │            describe)    vocabulary,         by stack,    conventions,  /craft, verified
                  │                         decisions)          vetted)      loadout)      before "done")

 existing project ──▶ /retrofit ──▶ reads the code ──▶ fixes CLAUDE.md ──▶ /shop
```

## The pieces

| | What it does |
|---|---|
| **`/kickoff`** | Offers *grill me* (default) or *just describe it*. Interviews one question at a time with a recommended answer each time, translates my words into proper technical terms, writes `PROJECT_BRIEF.md`, `CLAUDE.md` and `DESIGN.md`, sets up test and lint commands, and plans the first vertical slice. |
| **`/retrofit`** | For projects already underway. Reads the code and git history instead of interviewing, asks at most two questions, fixes the project's `CLAUDE.md`, and shops for what's missing. |
| **`/shop`** | Detects the stack, sorts needs into six buckets, and proposes at most 8 skills from the vetted catalog, then my GitHub, then public registries. Explains every risk flag and installs only after I say yes. `/shop refresh` suggests only what's new since last time. |
| **`/craft`** | The quality bar: deep modules, honest names, earned abstractions, a slop list, and a polish pass that ends with running the proof. |
| **Catalog** | `skills/shop/catalog.md`: every skill that cleared the bar, by bucket, with flags and "pick one per job" rules. |
| **Research** | `research/`: the six reports behind the catalog, with evidence, sources and everything that got rejected and why. |
| **`newproject`** | Makes the folder, runs `git init`, and opens Claude straight into `/kickoff`. `--github` also creates a private repo, but only if `gh` is signed in as the account in `config.sh`. |
| **Hook** | Offers `/kickoff` when a session opens in a brand-new folder. Also carries lean mode. |

## The six buckets

Six research agents searched for skills in each bucket and held every candidate to the same bar (`research/RUBRIC.md`): a proven author, real evidence, instructions read in full, safe, maintained, and adding something new. Most failed.

| Bucket | Highlights |
|---|---|
| **1. Code craft by stack** | Vercel's React rules, Matteo Collina's Node and TypeScript skills, Paul Hudson's SwiftUI, Astral's uv/ruff/ty, Apollo's Rust |
| **2. Architecture and backend** | Addy Osmani's API design and security, Supabase's Postgres rules (95% eval impact), Sentry security review, Prisma, Cloudflare, Stripe, Better Auth |
| **3. Mapping and context** | Anthropic's claude-md-improver, Matt Pocock's domain-modeling, LSP plugins for "where does X live" |
| **4. Token efficiency** | Most tools failed paired tests. What survived: JetBrains' lean rules (−18% median cost), ast-grep outlines, and leaner habits |
| **5. Design systems and frontend** | Impeccable, Vercel's Web Interface Guidelines, Emil Kowalski's motion skills, official shadcn and Figma skills, Addy Osmani's accessibility loop |
| **6. Validation loops** | Lauren Tan's project-specific verification harness, Microsoft's playwright-cli, Hamel Husain and Shreya Shankar's evals, Trail of Bits property testing |

## Set up a machine

```bash
git clone https://github.com/Perc1k/GroundWork ~/Developer/GroundWork
cd ~/Developer/GroundWork
./bootstrap.sh --all
```

| Flag | Adds |
|---|---|
| *(none)* | Links my skills, global `CLAUDE.md` block, `newproject` |
| `--core` | The vetted global core (catalog section 0) |
| `--impeccable` | With `--core`: Impeccable instead of frontend-design. It downloads a checksum-verified binary, so read its flag in the catalog first. |
| `--hook` | The session hook in `~/.claude/settings.json` (backed up first) |
| `--all` | `--core` and `--hook` |

Re-run any time to update. It changes things in place and keeps backups (`*.bak`).

Needs: Claude Code, Node.js (for `npx`), and the GitHub CLI (`brew install gh`) for `--github`. Optional: `brew install ast-grep` for code outlines. Edit `config.sh` for the GitHub account, projects folder and lean mode.

### Lean mode

Set `LEAN_MODE="on"` in `config.sh` (needs `--hook`). It injects JetBrains' token-saving rules into every session: one-pass recon, narrow reads, stop when the check passes. In their paired tests it cut median cost 17.9% with no quality change, though a later run found −10%. It's off by default because it discourages building tests the task didn't ask for. An explicit test request or `/tdd` still wins.

## Adding a skill

```bash
mkdir skills/<name> && $EDITOR skills/<name>/SKILL.md   # frontmatter: name + description
./bootstrap.sh
```

The description is what Claude matches on, so say exactly when to use it. To add a third-party skill to the catalog, read its `SKILL.md` first, hold it to `research/RUBRIC.md`, and record it with its flags.

## Use it yourself

Fork it, then edit `config.sh` (your GitHub login and projects folder) and the "Talking to me" section of `CLAUDE.global.md`. Third-party skills aren't copied into this repo; `bootstrap.sh --core` installs them from their own authors, under their own licenses. The one exception is lean mode's instruction file, vendored under MIT from JetBrains.

## Rules

- Read a skill before installing it. Skills are standing instructions with my permissions.
- One skill per job. Overlapping skills fight.
- Global set stays small. Everything else is per project, via `/shop`.

## Credits

Core skills by [Matt Pocock](https://github.com/mattpocock/skills), [Jesse Vincent (Superpowers)](https://github.com/obra/superpowers), [Lauren Tan (pstack)](https://github.com/cursor/plugins/tree/main/pstack), [Anthropic](https://github.com/anthropics/skills), [Vercel](https://github.com/vercel-labs/agent-skills), [Emil Kowalski](https://github.com/emilkowalski/skills) and [ast-grep](https://github.com/ast-grep/agent-skill). Lean mode from [JetBrains benjamin-plus](https://github.com/JetBrains/benjamin-plus-skill). MIT licensed.
