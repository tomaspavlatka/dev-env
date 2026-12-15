#!/bin/sh

# ShellCheck - lints the Bash in this repo (dev-* and run/*.sh).
if brew list --formula | grep -q "^shellcheck$"; then
  echo "shellcheck is already installed. Attempting to update..."
  brew upgrade shellcheck
else
  echo "shellcheck is not installed. Installing..."
  brew install shellcheck
fi
