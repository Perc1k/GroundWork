# Security audit of the pinned skills

**Date:** 2026-12-18 · **Scope:** all 16 skills in `skills.lock` at their pinned commits, and the `skills@1.11.0` installer · **Method:** AI-assisted review (Claude), with every check below run, not assumed.

GroundWork's own skills (kickoff, retrofit, shop, launch, craft) are not covered here; they are plain instructions written in this repo, with no scripts or hooks. The plugin installs only those five.

## How it was checked

1. **Exact copies.** Each repo was cloned at the pinned SHA. Then a real `./bootstrap.sh --core --impeccable` install ran into a throwaway home folder, and every installed skill was compared byte for byte with the audited copy. Fifteen matched the folder named after the skill. For Impeccable, which ships 25 copies of itself, the installer took `.agents/skills/impeccable`, so that copy is the one audited. 107 files in total.
2. **Pattern scan** of every file for network calls, destructive commands, credential access, code execution and installs, instructions aimed at the agent ("don't ask", "ignore previous", "silently"), persistence (shell profiles, settings, hooks), and hidden content (zero-width or bidirectional Unicode, HTML comments, long encoded strings).
3. **Full read** of every `SKILL.md`, reference file and script. Hits from step 2 were read in context.
4. **Impeccable's engine:** its Rust source (639 files, same repo) was searched for every network path, and the code for accounts, uploads, telemetry, the design "roll", image generation and the browser was read. The released Linux and macOS (Apple silicon) binaries for v0.1.51 were downloaded; both match the SHA-256 the skill pins, and the hosts compiled into them match the source.
5. **Installer:** the npm tarball for `skills@1.11.0` was unpacked and its install scripts, dependencies, telemetry and audit code read.

Hidden content: none found in any skill.

## Results

| Skill | Source @ pin | Files | Runs code | Network | Writes | Verdict |
|---|---|---|---|---|---|---|
| codebase-design | mattpocock/skills @ 61703f8 | 4 | No | No | Nothing | Safe. Can start 3+ subagents (tokens, not risk). |
| tdd | mattpocock/skills @ 61703f8 | 4 | No | No | Nothing beyond your tests | Safe |
| domain-modeling | mattpocock/skills @ 61703f8 | 4 | No | No | Edits `GLOSSARY.md` as terms settle, without asking; creates and deletes ADRs in `docs/adr/` (git keeps them) | Safe; know it edits |
| systematic-debugging | obra/superpowers @ 522986d | 6 | `find-polluter.sh` runs `npm test` once per test file, when used | No | Nothing | Safe. Its CI-signing example prints SET/UNSET, never a secret's value. |
| verification-before-completion | obra/superpowers @ 522986d | 1 | No | No | Nothing | Safe |
| claude-md-improver | anthropics/claude-plugins-official @ 03ee161 | 4 | No | No | `CLAUDE.md`, after showing a report and asking | Safe |
| web-design-guidelines | vercel-labs/agent-skills @ 18e8440 | 2 | No | No. Rules ship inside the skill (SHA-256 verified) and it says never to fetch them; `curl` appears only in maintainer update steps | Nothing | Safe |
| emil-design-eng | emilkowalski/skills @ 82d613b | 1 | No | Links only | Nothing | Safe |
| reframe | cursor/plugins @ 6ddd435 | 1 | No | Opens the links it cites, to check them | Nothing | Safe; slash command only |
| sharpen | cursor/plugins @ 6ddd435 | 1 | No | No | Nothing | Safe; slash command only |
| unslop | cursor/plugins @ 6ddd435 | 1 | No | No | Nothing | Safe; slash command only |
| create-verification-skill | backnotprop/pstack @ 1f97edc | 5 | Starts your app and helper scripts it writes | Local only | `.claude/skills/verify-<app>/` | Safe; slash command only |
| maintain-verification-skill | backnotprop/pstack @ 1f97edc | 2 | Drives your app | **Creates a branch and opens a pull request** | Its verify skill only | Safe; slash command only; reaches your remote |
| frontend-design | anthropics/skills @ c82f95b | 2 | No | No | Nothing | Safe (per project via `/shop`) |
| ast-grep-outline | ast-grep/agent-skill @ eeaf83b | 1 | Runs `ast-grep` (read-only) | No | Nothing | Safe (per project via `/shop`) |
| **impeccable** | pbakaus/impeccable @ e27f603 | 68 | **Downloads and runs a native program** each design session | **Yes, see below** | `.impeccable/` in the project, `~/.impeccable/` cache; Claude Code hooks only after `hooks on` | **Use with care.** Opt-in (`--impeccable`). Not for managed machines without approval. |

Fifteen of the sixteen are instructions plus, at most, one small script. None reads credentials, calls home, hides text, or tells the agent to skip asking.

## Impeccable in detail

Impeccable is well built and unusually careful, but it is a real program with network features, so it gets its own section.

- **The download.** The launcher fetches only from Impeccable's GitHub releases and refuses any file whose SHA-256 doesn't match `engine-checksums.txt`, which ships inside the pinned skill. Both binaries checked here matched. Limit: this proves you get what the maintainer published, not that it was built from the public source.
- **Signed out, every design direction "roll"** sends a request to `impeccable.style/api/roll` carrying a random 128-bit number, the step type, page mode, platform and Impeccable's version (and, like any request, your IP address). No code, file names or project text. This happens **even with telemetry off**; the source says only `IMPECCABLE_OFFLINE=1` skips it.
- **Usage data** (which design option you picked) is sent only after you answer Impeccable's usage question with yes. `DO_NOT_TRACK=1` or `IMPECCABLE_NO_TELEMETRY=1` stops it.
- **Signed in (paid account only):** it can upload `DESIGN.md` and critique reports. Each kind starts off and needs your explicit yes at your own terminal. Agent and CI runs never prompt and never switch one on.
- **Image generation** (`generate-image`) uses `OPENAI_API_KEY` if it's set in your environment, so it would spend on that OpenAI account and send reference images to OpenAI. Without the key it tells the agent to use another tool.
- **Hooks.** `impeccable hooks on` adds entries to Claude Code settings (the project's `.claude/settings.local.json`, or your user settings) that run the engine after every UI edit. Its own docs say the hook runs unsandboxed with the agent's environment and network. After you consent once, each session re-installs missing entries. `impeccable hooks off` or `reset` undoes it.
- **Live mode** adds a `<script src="http://localhost:…">` tag to your development page and talks only to Impeccable's local helper, using a per-session token. No outside hosts, no cookies, no `eval`. Cleanup removes the tag unless you pass `--keep-inject`; check for leftovers before committing.
- **Five `.toml` subagents** are in Codex's format. Claude Code doesn't load them.
- **skills.sh's ratings** (Snyk "Fail", Socket "Warn") fit the behavior above: downloading and executing a binary, network access and settings writes. This review found nothing hidden or deceptive behind them.

**Fully offline Impeccable:** set `IMPECCABLE_OFFLINE=1` and `DO_NOT_TRACK=1` in your shell.

## The installer (`skills@1.11.0`)

- No install scripts. Three dependencies (`tar`, `yaml`, `nostics`). Writes the skill folders and `~/.agents/.skill-lock.json`, nothing else.
- **Usage telemetry is on by default**: event, skill names, counts, agent, source URL and, for `find`, the search text, sent to `skills.sh`. GroundWork now passes `--no-telemetry` on every call it makes.
- **Security audit lookup:** sends the public repo name and skill names to `skills.sh` and warns if third parties (Snyk, Socket) flag them. `--no-telemetry` and `config set telemetry false` both leave this on, which is the right default. Only `DO_NOT_TRACK=1` or `DISABLE_TELEMETRY=1` turns it off as well.

## Problems this audit found in GroundWork, now fixed

- The drift check watched the first copy of a skill it found. For Impeccable that was `.agent/`, not the installed `.agents/`. It now watches every copy (test fixtures excepted).
- `SECURITY.md` said `config set telemetry false` turns the installer's network use off; it only stops usage tracking.
- GroundWork's installs sent usage telemetry; they now pass `--no-telemetry`.

## Limits

This is a careful AI-assisted review with real checks, not a professional penetration test. The Impeccable engine's network code was read in full, but not all 639 source files line by line, and reproducible builds weren't checked. Pins mean this audit stays true until a pin changes; the weekly drift check flags any change for a fresh review.
