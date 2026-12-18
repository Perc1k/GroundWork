# Speed setup: templates for a project

Used by kickoff (step 3) and retrofit (step 3). Each piece cuts turns or context. Propose them, show the exact files, and write them only after the user approves. Settings in `.claude/settings.json` are shared with everyone who clones the repo; use `.claude/settings.local.json` for personal-only settings.

## 1. Pre-approved safe commands (fewer permission stalls)

Allow the project's own read-only and verification commands, and block reading secrets. Use the commands that really exist in the project (package.json scripts, Makefile, pyproject). Never allow deploys, pushes, publishing, database writes or `rm`.

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "permissions": {
    "allow": [
      "Bash(npm run test *)",
      "Bash(npm run lint *)",
      "Bash(npm run typecheck *)",
      "Bash(npm run build)",
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)"
    ]
  }
}
```

Swap in the stack's equivalents: `pnpm`/`bun`/`yarn`, `pytest`, `ruff check`, `uv run`, `swift test`, `cargo test`, `go test ./...`. Merge into an existing settings file; never replace other keys. Teammates' allow rules from a committed file apply after they trust the folder.

## 2. Format after every edit (no turns spent fixing formatting)

Save as `.claude/hooks/format.sh` (executable) and register it. It formats only the file Claude just edited, only with a formatter the project already has, and always exits 0, so it can never block an edit.

```bash
#!/usr/bin/env bash
# Formats the file Claude just edited with the project's own formatter. Never blocks (always exits 0).
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
file="$(grep -o '"file_path" *: *"[^"]*"' | head -1 | sed 's/.*: *"\(.*\)"$/\1/')"
[ -n "$file" ] && [ -f "$file" ] || exit 0
case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.html|*.md|*.mdx|*.vue|*.svelte)
    if [ -x node_modules/.bin/biome ]; then node_modules/.bin/biome format --write "$file"
    elif [ -x node_modules/.bin/prettier ]; then node_modules/.bin/prettier --write --log-level warn "$file"; fi ;;
  *.py) command -v ruff >/dev/null && ruff format --quiet "$file" ;;
  *.swift) command -v swift-format >/dev/null && swift-format format --in-place "$file" ;;
  *.rs) command -v rustfmt >/dev/null && rustfmt --edition 2021 "$file" ;;
  *.go) command -v gofmt >/dev/null && gofmt -w "$file" ;;
esac >/dev/null 2>&1
exit 0
```

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/format.sh" }]
      }
    ]
  }
}
```

Keep only the branches for the project's languages. Skip this if the project has no formatter yet; set one up first (Prettier or Biome for web, ruff for Python).

## 3. Context that loads only where it's needed (big or multi-area repos)

Keep the root `CLAUDE.md` short (aim for under 80 lines; Anthropic's ceiling is 200). Move area-specific conventions out of it:

- **Path-scoped rules**, `.claude/rules/<area>.md`, load only when Claude reads or edits matching files:

  ```markdown
  ---
  paths:
    - "src/api/**/*.ts"
  ---
  - Validate request bodies with the schemas in src/api/schemas/.
  - Every new endpoint needs an entry in openapi.yaml.
  ```

- **Folder `CLAUDE.md` files** live next to the code they describe and load on demand. Use them when a folder has its own owners or conventions.

Good candidates: anything in the root file that applies to only one folder or file type, and anything Claude keeps getting wrong in one area.

## 4. Session habits (mention once, in the kickoff summary)

- `/clear` between unrelated tasks. It's free; a long, mixed conversation is re-read on every turn.
- `/usage` and `/context` show where tokens go. Fix the biggest item first.
