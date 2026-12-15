#!/bin/sh

# Ruff - Python formatter, run on save by conform.nvim in Neovim.
if brew list --formula | grep -q "^ruff$"; then
  echo "ruff is already installed. Attempting to update..."
  brew upgrade ruff
else
  echo "ruff is not installed. Installing..."
  brew install ruff
fi
