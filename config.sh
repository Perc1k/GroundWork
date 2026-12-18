# shellcheck shell=bash
# shellcheck disable=SC2034  # variables are read by the scripts that source this file
# Shared GroundWork defaults. Don't put personal settings here:
# copy config.local.example.sh to config.local.sh (git-ignored) and override there.
# Sourced by scripts/newproject and hooks/session-start.sh.

# Where `newproject` creates projects.
PROJECTS_DIR="$HOME/Developer"

# GitHub account allowed for `newproject --github`. Empty means --github is refused
# until you set it in config.local.sh.
GITHUB_USER=""

# Lean mode: "on" injects JetBrains' measured token-saving rules into every session
# (needs ./bootstrap.sh --hook). See skills/shop/catalog.md, "Token efficiency".
LEAN_MODE="off"
