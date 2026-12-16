#!/bin/sh

# mise - tool version manager. Installs node, terraform and the global npm tools
# (corepack, language servers) declared in env/.config/mise/config.toml, and
# switches node per project from its .nvmrc. mise itself comes from the Brewfile.
if ! command -v mise >/dev/null 2>&1; then
  echo "mise is not installed (brew bundle failed?). Skipping."
  exit 0
fi

# Read the config from the repo, so this works before dev-env has deployed it.
MISE_GLOBAL_CONFIG_FILE="$(cd "$(dirname "$0")/.." && pwd)/env/.config/mise/config.toml"
export MISE_GLOBAL_CONFIG_FILE

# install adds missing tools; upgrade moves "latest" and ranges like "24" forward.
mise install
mise upgrade

# A Homebrew yarn lands in /opt/homebrew/bin and wins over corepack's yarn wherever
# mise is not active, where it then refuses a pinned packageManager.
if brew list --formula 2>/dev/null | grep -qx yarn; then
  echo "WARNING: Homebrew yarn is installed and shadows corepack. Remove it with"
  echo "         ./dev-remove yarn --real"
fi
