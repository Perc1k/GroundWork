#!/usr/bin/env bash
# Sets up GroundWork on this machine. Safe to re-run.
#
#   ./bootstrap.sh            link my skills, install global CLAUDE.md block, add `newproject`
#   ./bootstrap.sh --core        also install the vetted third-party core skills (skills/shop/catalog.md, section 0)
#   ./bootstrap.sh --impeccable  with --core: use Impeccable instead of frontend-design (see its flag in the catalog)
#   ./bootstrap.sh --hook        also add the session-start hook (kickoff nudge, and lean mode if on in config.sh)
#   ./bootstrap.sh --all         --core and --hook

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SKILLS_DIR="$CLAUDE_DIR/skills"
BIN_DIR="$HOME/.local/bin"
START="<!-- groundwork:start -->"
END="<!-- groundwork:end -->"

want_core=false
want_hook=false
want_impeccable=false
for arg in "$@"; do
  case "$arg" in
    --core) want_core=true ;;
    --hook) want_hook=true ;;
    --impeccable) want_impeccable=true ;;
    --all) want_core=true; want_hook=true ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

say() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()  { printf '  \033[32m✓\033[0m %s\n' "$*"; }
skip(){ printf '  \033[33m–\033[0m %s\n' "$*"; }

say "1. Linking my skills into $SKILLS_DIR"
mkdir -p "$SKILLS_DIR"
for skill in "$REPO"/skills/*/; do
  name="$(basename "$skill")"
  dest="$SKILLS_DIR/$name"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    skip "$name: a real folder already exists there, left alone"
    continue
  fi
  ln -sfn "${skill%/}" "$dest"
  ok "$name"
done

say "2. Global instructions in $CLAUDE_DIR/CLAUDE.md"
target="$CLAUDE_DIR/CLAUDE.md"
touch "$target"
block="$(printf '%s\n%s\n%s' "$START" "$(cat "$REPO/CLAUDE.global.md")" "$END")"
if grep -qF "$START" "$target"; then
  cp "$target" "$target.bak"
  # Replace the existing block, keep everything else.
  awk -v start="$START" -v end="$END" -v file="$REPO/CLAUDE.global.md" '
    $0 == start { print; while ((getline line < file) > 0) print line; skipping = 1; next }
    $0 == end   { skipping = 0 }
    !skipping   { print }
  ' "$target.bak" > "$target"
  ok "updated block (backup: CLAUDE.md.bak)"
else
  [ -s "$target" ] && printf '\n' >> "$target"
  printf '%s\n' "$block" >> "$target"
  ok "added block"
fi

say "3. newproject command in $BIN_DIR"
mkdir -p "$BIN_DIR"
chmod +x "$REPO/bin/newproject" "$REPO/hooks/session-start.sh"
ln -sfn "$REPO/bin/newproject" "$BIN_DIR/newproject"
ok "newproject"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) skip "$BIN_DIR is not on your PATH. Add this to ~/.zshrc:  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

if $want_core; then
  say "4. Core third-party skills (global)"
  command -v npx >/dev/null || { echo "npx not found. Install Node.js first." >&2; exit 1; }
  install_skill() {  # repo skill
    # </dev/null keeps npx from swallowing the caller's stdin.
    if npx -y skills add "$1" -s "$2" -g -a claude-code -y </dev/null >/dev/null 2>&1; then
      ok "$2  ($1)"
    else
      skip "$2 failed. Try: npx skills add $1 -s $2 -g -a claude-code"
    fi
  }
  while read -r repo skill; do
    [ -z "$repo" ] && continue
    install_skill "$repo" "$skill"
  done <<'EOF'
mattpocock/skills codebase-design
mattpocock/skills tdd
mattpocock/skills domain-modeling
obra/superpowers systematic-debugging
obra/superpowers verification-before-completion
anthropics/claude-plugins-official claude-md-improver
vercel-labs/agent-skills web-design-guidelines
emilkowalski/skills emil-design-eng
backnotprop/pstack reframe
backnotprop/pstack sharpen
backnotprop/pstack unslop
backnotprop/pstack create-verification-skill
backnotprop/pstack maintain-verification-skill
EOF

  if $want_impeccable; then
    install_skill pbakaus/impeccable impeccable
    if [ -e "$SKILLS_DIR/frontend-design" ]; then
      npx -y skills remove frontend-design -g -a claude-code -y </dev/null >/dev/null 2>&1 \
        && ok "removed frontend-design (Impeccable replaces it)" \
        || skip "remove frontend-design yourself: npx skills remove frontend-design -g"
    fi
  elif [ -e "$SKILLS_DIR/impeccable" ]; then
    skip "impeccable is installed, so frontend-design was skipped (never both)"
  else
    install_skill anthropics/skills frontend-design
  fi

  if command -v ast-grep >/dev/null; then
    install_skill ast-grep/agent-skill ast-grep-outline
  else
    skip "ast-grep-outline skipped: install the CLI first (brew install ast-grep), then re-run"
  fi
fi

if $want_hook; then
  say "5. Session-start hook in $CLAUDE_DIR/settings.json"
  command -v node >/dev/null || { echo "node not found. Install Node.js first." >&2; exit 1; }
  settings="$CLAUDE_DIR/settings.json"
  [ -f "$settings" ] && cp "$settings" "$settings.bak"
  HOOK_CMD="$REPO/hooks/session-start.sh" SETTINGS="$settings" node -e '
    const fs = require("fs");
    const path = process.env.SETTINGS, cmd = process.env.HOOK_CMD;
    const s = fs.existsSync(path) ? JSON.parse(fs.readFileSync(path, "utf8") || "{}") : {};
    s.hooks ??= {};
    s.hooks.SessionStart ??= [];
    const matcher = "startup|resume|clear|compact";
    const group = s.hooks.SessionStart.find(g => (g.hooks || []).some(h => h.command === cmd));
    if (!group) s.hooks.SessionStart.push({ matcher, hooks: [{ type: "command", command: cmd }] });
    else group.matcher = matcher;
    fs.writeFileSync(path, JSON.stringify(s, null, 2) + "\n");
    console.log(group ? "  – hook already present (matcher refreshed)" : "  \u001b[32m✓\u001b[0m hook added (backup: settings.json.bak)");
  '
fi

echo
say "Done. Start something:  newproject <name>"
