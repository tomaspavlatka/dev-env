#!/bin/sh

# gitleaks - scans git history and staged changes for secrets. This repo is public.
if brew list --formula | grep -q "^gitleaks$"; then
  echo "gitleaks is already installed. Attempting to update..."
  brew upgrade gitleaks
else
  echo "gitleaks is not installed. Installing..."
  brew install gitleaks
fi

# Point this repo, and only this repo, at the tracked hooks in .githooks/. Not set
# globally in .gitconfig: that would replace the husky hooks in work repos.
git -C "$(dirname "$0")/.." config core.hooksPath .githooks
