# Review 1: shell scripts (correctness and portability)

Scope: `bootstrap.sh`, `bin/newproject`, `hooks/session-start.sh`, `config.sh`. Everything below was run against a copy of the repo with fake `HOME`, `gh`, `claude`, `npx` and BSD-style `readlink`. shellcheck 0.12.0 was run.

**Verdict: ready after fixes.** One silent-data-loss bug in the CLAUDE.md merge needs fixing before colleagues run this on a machine they care about.

## BLOCKER

### B1. CLAUDE.md merge deletes user content, and the next run deletes the backup too (bootstrap.sh:54-62) — VERIFIED
- **Missing end marker:** the awk keeps `skipping=1` until EOF, so every user line after `<!-- groundwork:start -->` is deleted. Test: my "never push to main" rule was gone after run 1. It was only in `CLAUDE.md.bak`, and run 2 overwrote that backup with the already-truncated file, so the rule was lost for good. The output also has no end marker, so anything the user adds below the block later gets deleted on every future run.
- **Marker found but not replaced:** `grep -qF` matches the marker anywhere in a line, but awk needs `$0 == start`. With CRLF line endings, a trailing space, or the marker mentioned in prose, the script prints "✓ updated block" while the stale block stays and the new block is never written (0 copies of "How I work").
- **Two blocks:** the second one comes out empty, because `getline < file` is never closed.

Fix: validate first, write to a temp file, and keep one backup per run.
```bash
norm() { tr -d '\r' < "$target"; }
starts=$(norm | grep -cxF "$START" || true); ends=$(norm | grep -cxF "$END" || true)
if [ "$starts" = 1 ] && [ "$ends" = 1 ]; then
  cp "$target" "$target.$(date +%Y%m%d-%H%M%S).bak"
  norm | awk -v start="$START" -v end="$END" -v file="$REPO/CLAUDE.global.md" '
    $0==start{print; while((getline l < file)>0) print l; close(file); skip=1; next}
    $0==end{skip=0} !skip' > "$target.tmp" && mv "$target.tmp" "$target"
elif [ "$starts" = 0 ] && [ "$ends" = 0 ]; then  # append as today
  :
else
  echo "CLAUDE.md has $starts start / $ends end GroundWork markers. Fix by hand; nothing changed." >&2; exit 1
fi
```

## SHOULD-FIX

### S1. The hook command is unquoted and tied to the repo path, so it breaks on spaces or when the repo moves (bootstrap.sh:134-145) — VERIFIED
`command` is the raw path. Claude Code runs hook commands through a shell (its docs tell you to quote `"$CLAUDE_PROJECT_DIR"` for this reason). With the repo at `My Projects/Group Work`, running the command through `sh -c` gives `sh: 1: /tmp/.../My: not found`, exit 127, so every session start errors. If the repo moves and bootstrap is re-run, the old entry stays (lookup is by exact path) and a second one is added. Result: two `SessionStart` entries, one dead.
Fix: point settings at a stable path and quote it. Symlink `~/.claude/hooks/groundwork-session-start.sh` to the repo's script, store the command `"$HOME/.claude/hooks/groundwork-session-start.sh"` (with literal double quotes), and match existing entries with `h.command.includes("groundwork-session-start.sh") || h.command.endsWith("/hooks/session-start.sh")` so the old form gets replaced. A moved repo then only needs its symlink re-pointed.

### S2. No uninstall path — VERIFIED (no `uninstall` anywhere in the repo)
A colleague trying this has to find and remove 4 skill symlinks, `~/.local/bin/newproject`, the marker block, the settings.json hook and 14 npx-installed skills by hand. Add `./bootstrap.sh --uninstall`. It should remove only the symlinks that point into `$REPO`, remove `~/.local/bin/newproject` if it links into `$REPO`, remove the marker block (same validation as B1), and filter the GroundWork entry out of `SessionStart` with node. It should not remove third-party skills automatically; print `npx skills remove … -g` lines for those. Document it in the README.

### S3. `--core` failures are silenced and still exit 0 (bootstrap.sh:84-88) — VERIFIED
With npm blocked (common on managed laptops behind a proxy), all 14 installs print "failed. Try: …" without saying why, then "Done." and exit 0. Fix: send stderr to a log, report the first error line, and exit non-zero at the end:
```bash
log="$(mktemp)"; failed=0
if npx -y skills add "$1" -s "$2" -g -a claude-code -y </dev/null >>"$log" 2>&1; then ok …
else failed=$((failed+1)); skip "$2 failed: $(tail -1 "$log")"; fi
# at end: [ "$failed" -gt 0 ] && { echo "$failed skills failed; full log: $log" >&2; exit 1; }
```
Also pin the CLI version (`npx -y skills@X.Y.Z`). Today every call runs whatever `skills` is latest on npm.

### S4. `newproject` leaves a half-made project that blocks a retry (bin/newproject:42-50) — VERIFIED
If `gh repo create` fails (name taken, no network), the script has already run `mkdir` and `git init`, so a re-run says "already exists". The same happens if `git` is missing or older than 2.28 (no `init -b`). Fix: do every check before `mkdir`: `command -v git`, and `gh repo view "$GITHUB_USER/$name" >/dev/null 2>&1 && { echo "repo exists" >&2; exit 1; }`. Then, after `mkdir`, add `trap 'rm -rf "$dir"' ERR` and clear it (`trap - ERR`) once everything has succeeded.

### S5. The "new project" check fires in the wrong places and is slow in big repos (hooks/session-start.sh:23-31) — VERIFIED
- It fires inside the **GroundWork repo itself** (23 files, 3 commits, no CLAUDE.md). Tested: it nudged `/kickoff`.
- It fires in a fresh clone of any small existing repo (it should offer `/retrofit` there), in projects that keep their instructions in `.claude/CLAUDE.md` or `AGENTS.md`, and in folders that aren't projects at all, like `~/Desktop` or `/tmp`.
- `git rev-list --count HEAD` runs even when the file count has already decided the answer. On a 300k-commit repo the hook took **1.02 s** on every startup. With `--max-count=6` it takes 0.018 s.

Fix:
```bash
for f in PROJECT_BRIEF.md CLAUDE.md .claude/CLAUDE.md AGENTS.md; do [ -f "$dir/$f" ] && exit 0; done
files=$(…same find…); [ "$files" -gt 25 ] && exit 0
commits=$(git -C "$dir" rev-list --count --max-count=6 HEAD 2>/dev/null || echo 0)
[ "$commits" -gt 5 ] && exit 0
[ "$commits" -gt 0 ] && [ "$files" -gt 3 ] && exit 0   # existing code: leave it to /retrofit
```

### S6. `config.sh` breaks easily (config.sh, bin/newproject:12,27,36) — VERIFIED
- If a colleague deletes `GITHUB_USER`, `set -u` aborts with `GITHUB_USER: unbound variable`.
- `PROJECTS_DIR="~/Code"` (tilde inside quotes) creates a literal `./~/Code/tilde` folder in the current directory.
- The login check is case-sensitive (`perc1k` ≠ `Perc1k`), but GitHub logins aren't.

Fix, after `source`:
```bash
: "${PROJECTS_DIR:=$HOME/Developer}" "${GITHUB_USER:=}"
PROJECTS_DIR="${PROJECTS_DIR/#\~/$HOME}"
[ "$(printf %s "$login" | tr A-Z a-z)" = "$(printf %s "$GITHUB_USER" | tr A-Z a-z)" ]
```
(`tr` instead of `${x,,}` for bash 3.2.) Also fix the header comment: bootstrap.sh doesn't source config.sh; the hook does.

## NICE-TO-HAVE
- **Flags ignored without a message** — VERIFIED. `--impeccable` without `--core` does nothing and says nothing (bootstrap.sh:109). `newproject foo --githb` silently creates a local-only project (newproject:16). Reject unknown or extra arguments.
- **settings.json edge cases** — VERIFIED, file stays safe. Invalid JSON (trailing comma), `null`, or a non-array `SessionStart` each give a raw Node stack trace. The file isn't modified, which is good, but print one plain line instead. bootstrap.sh:145 says "backup: settings.json.bak" even when no backup was made. `??=` needs Node 15+, and `--hook` needs Node at all, though native-installer Claude Code users may not have it.
- **Existing symlinks get replaced** — SUSPECTED. bootstrap.sh:42 only protects real folders. An existing `shop`/`craft` *symlink* (e.g. a third-party skill installed by `npx skills`, which uses symlinks) is replaced without warning. Also, symlinks for skills removed from the repo are left dangling. Fix: skip any link whose `readlink` isn't under `$REPO`, and prune dangling links that point into `$REPO`.
- **`readlink -f` fallback** — VERIFIED with a fake BSD readlink. Without `-f` (macOS before 12.3) the script falls back to `python3`. With no `python3` it exits 127, and on a Mac without the Command Line Tools, `/usr/bin/python3` is a stub that opens an install dialog. A pure-bash `while [ -L "$p" ]` loop removes the dependency.
- **Backups are overwritten** on every run (`*.bak`), so the README's promise that it "keeps backups" lasts only one run. Use timestamped backups (see B1).
- **Lint and tests** — VERIFIED. shellcheck is clean except SC2015 at bootstrap.sh:112-114 (`A && B || C`; use `if`) and SC2148 for config.sh (add `# shellcheck shell=bash`). Add a CI workflow running `shellcheck -x` plus a fake-HOME smoke test.

## Portability notes (no action needed)
- **bash 3.2** — SUSPECTED OK. I couldn't run real bash 3.2 (building it was blocked in this sandbox), so this is a static read. I found no bash 4+ features: no assoc arrays, `mapfile`, `${x,,}`, `|&` or `[[ -v`. The `=~` regex is unquoted, which is correct for 3.2+. No arrays are expanded under `set -u`.
- **BSD tools** — VERIFIED as portable. `grep -oE`, `find -path … -prune`, `ln -sfn`, awk `getline <file`, and `wc -l` padding (trimmed with `tr`) all behave the same on macOS.
- **zsh** — VERIFIED. Every script is executed through its bash shebang and never sourced by zsh; config.sh is only sourced by bash. Running `source bootstrap.sh` from a zsh prompt would apply `set -euo pipefail` and `exit` to the user's own terminal, but the README only shows `./bootstrap.sh`.

## What's genuinely good
- Re-running is idempotent: CLAUDE.md md5 was identical after runs 1 and 2, and the hook entry wasn't duplicated (same path).
- The hook can't break a session: no `set -e`, exit 0, it handles a missing `source` or empty stdin, and it only nudges on `startup`.
- Real skill folders and invalid settings.json are left untouched instead of being overwritten.
