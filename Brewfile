# Homebrew packages, installed and upgraded by ./dev-run through `brew bundle`.
# Packages that need extra steps keep a script in run/ (forto-cli, mise, gitleaks).

# --- formulae

# Docker Compose - compose CLI; Tilt's docker_compose() and `podman compose` call it.
brew "docker-compose"

# fzf - fuzzy finder for the terminal; powers file/history pickers (Ctrl-R, Ctrl-T).
brew "fzf"

# GitHub CLI - talk to GitHub from the terminal (run `gh auth login` once after install).
brew "gh"

# gitleaks - scans git history and staged changes for secrets. This repo is public.
brew "gitleaks"

# GNU sed - the Linux version of sed; macOS ships BSD sed, whose syntax differs.
brew "gsed"

# Helm - package manager for Kubernetes; installs/upgrades apps via charts.
brew "helm"

# Hugo - static site generator; builds websites from Markdown.
brew "hugo"

# jq - JSON processor. kpods in env/.zshrc and run/claude-settings.sh need it; do not rely on /usr/bin/jq, which only newer macOS versions ship.
brew "jq"

# kubectl - the Kubernetes CLI; talks to clusters.
brew "kubectl"

# kubectx - interactive fzf pickers for Kubernetes contexts (kubectx) and namespaces (kubens).
# Replaces the blendle/blendle ktx+kns pair; that tap has been unmaintained since 2021 and
# Homebrew 7 refuses to load formulae from untrusted taps. Aliases ktx/kns live in env/.zshrc.
brew "kubectx"

# mise - tool version manager. Installs node, terraform and the global npm tools
# (corepack, language servers) declared in env/.config/mise/config.toml, and
# switches node per project from its .nvmrc.
brew "mise"

# mongosh - the MongoDB shell; CLI for querying/administering MongoDB.
brew "mongosh"

# Neovim - the editor (config lives in env/.config/nvim).
brew "neovim"

# pass - CLI password manager; GPG-encrypted files in a git-backed store.
brew "pass"

# Podman - daemonless container engine; needs `podman machine init && podman machine start` once.
brew "podman"

# ripgrep (rg) - very fast recursive grep; respects .gitignore. Used by telescope in nvim.
brew "ripgrep"

# Ruff - Python formatter, run on save by conform.nvim in Neovim.
brew "ruff"

# saml2aws - logs into AWS via SAML/SSO and writes temporary credentials to ~/.aws.
brew "saml2aws"

# ShellCheck - lints the Bash in this repo (dev-* and run/*.sh).
brew "shellcheck"

# Syncthing - peer-to-peer file sync between your own devices (no cloud).
brew "syncthing"

# Tilt - runs a multi-service dev stack from a Tiltfile with live reload.
brew "tilt"

# tmux - terminal multiplexer; persistent sessions, splits, windows (see env/.tmux.conf).
brew "tmux"

# Tree-sitter CLI - nvim-treesitter's main branch compiles every parser with it,
# so without it :TSUpdate and install() fail and no parser is installed.
brew "tree-sitter-cli"

# watch - reruns a command every N seconds and shows the output full-screen.
brew "watch"

# yamllint - linter for YAML files (CircleCI configs, orbs, Helm values).
brew "yamllint"

# yt-dlp - downloads videos, captions and metadata from YouTube and other sites.
brew "yt-dlp"

# zoxide - smarter cd; jumps to frequently used directories by fuzzy name.
brew "zoxide"

# Zsh - the shell itself, via Homebrew so it stays newer than the macOS built-in.
brew "zsh"

# --- casks

# Alfred - launcher on Cmd+Space: apps, files and custom web searches.
cask "alfred"

# Claude Code - Anthropic's AI coding agent for the terminal.
cask "claude-code"

# Google Cloud CLI - gcloud/bq/gsutil. Needed to authenticate against Forto's
# Artifact Registry npm feed: the yarn plugin-gcp-auth in user-service shells out
# to gcloud for a token, so `yarn install` fails there without it.
#
# The cask used to be called google-cloud-sdk; it is gcloud-cli now, and it
# auto-updates itself, so `brew upgrade` is mostly a no-op.
cask "gcloud-cli"

# Handy - offline speech-to-text dictation (Whisper, Parakeet) into any app.
cask "handy"

# Insomnia - GUI client for testing REST/GraphQL/gRPC APIs (Postman alternative).
cask "insomnia"

# iTerm2 - macOS terminal emulator; replacement for Terminal.app.
cask "iterm2"

# Karabiner-Elements - low-level keyboard remapper for macOS (see env/.config/karabiner).
cask "karabiner-elements"

# Maccy - lightweight clipboard history manager for macOS.
cask "maccy"

# MongoDB Compass - GUI for browsing and querying MongoDB databases.
cask "mongodb-compass"

# MonitorControl - control external monitor brightness/volume from macOS.
cask "monitorcontrol"

# Obsidian - local Markdown note-taking app with backlinks/graph view.
cask "obsidian"
