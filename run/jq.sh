#!/bin/sh

# jq - JSON processor. kpods in env/.zshrc and run/claude-settings.sh need it; do not rely on /usr/bin/jq, which only newer macOS versions ship.
if brew list --formula | grep -q "^jq$"; then
  echo "jq is already installed. Attempting to update..."
  brew upgrade jq
else
  echo "jq is not installed. Installing..."
  brew install jq
fi
