#!/bin/sh

# gitleaks - scans git history and staged changes for secrets. This repo is public.
# The package itself comes from the Brewfile; this script only wires up the hook.
#
# Point this repo, and only this repo, at the tracked hooks in .githooks/. Not set
# globally in .gitconfig: that would replace the husky hooks in work repos.
git -C "$(dirname "$0")/.." config core.hooksPath .githooks
