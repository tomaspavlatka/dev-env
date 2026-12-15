#!/bin/sh

# lazygit - terminal UI for git, also opened from Neovim by lazygit.nvim.
if brew list --formula | grep -q "^lazygit$"; then
  echo "lazygit is already installed. Attempting to update..."
  brew upgrade lazygit
else
  echo "lazygit is not installed. Installing..."
  brew install lazygit
fi
