#!/bin/sh

# Tree-sitter CLI - nvim-treesitter's main branch compiles every parser with it,
# so without it :TSUpdate and install() fail and no parser is installed.
if brew list --formula | grep -q "^tree-sitter-cli$"; then
  echo "tree-sitter-cli is already installed. Attempting to update..."
  brew upgrade tree-sitter-cli
else
  echo "tree-sitter-cli is not installed. Installing..."
  brew install tree-sitter-cli
fi
