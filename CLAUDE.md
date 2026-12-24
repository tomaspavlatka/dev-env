# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Personal macOS developer environment configuration (dotfiles + tool installers). Pure Bash, no frameworks.

## Key Commands

```bash
./dev-env           # Dry run: shows what dotfiles would be deployed
./dev-env --real    # Deploy dotfiles from env/ to ~/ (stops if live files were edited)
./dev-env --real --force  # Deploy and overwrite live edits

./dev-run                      # Dry run: brew bundle check + lists the run/ scripts
./dev-run --real               # Install/update all tools
./dev-run neovim --real        # Install/update only matching Brewfile entries and scripts

./dev-remove nushell                       # Dry run: shows what would be removed
./dev-remove nushell --real                # Uninstall + delete its Brewfile entry and run/nushell.sh
./dev-remove nushell --real --keep-script  # Uninstall only, leave Brewfile and run/ untouched

./dev-detox                    # Dry run: lists what would be cleared
./dev-detox --real             # Move Desktop/Downloads/Documents contents to Trash
./dev-detox downloads --real   # Limit to one folder

./dev-remember                 # Dry run: lists the days it would collect
./dev-remember --real          # Write "memories - all.md" into the vault
./dev-remember 2026 --real     # One year
./dev-remember 2026-09 --real  # One month
./dev-remember --from 2025-06-01 --to 2025-06-30 --real
```

There are no build or test commands. Lint the Bash with:

```bash
shellcheck dev-env dev-run dev-remove dev-detox dev-remember run/*.sh
```

## Architecture

**Five scripts, two directories:**

- `dev-env` — Copies files from `env/` to their live locations (`~/.config/`, `~/.zshrc`, etc.). Does rm+copy, not merge: it copies to a `<target>.dev-env-new` staging path, then replaces the live file or directory, so a failed copy leaves the live config in place. Pass `--real` to apply. Finds the repo from its own location, so the checkout can live anywhere.
  - Live-edit check: each `--real` run saves what it deployed to `~/.local/state/dev-env/` (`$XDG_STATE_HOME/dev-env`), mirroring the paths under `$HOME`. Before writing, every run compares the live files with that snapshot; any difference is a live edit, and `--real` stops with exit 1 and deploys nothing. Copy the edit into `env/`, or pass `--force` to overwrite it. The comparison is with the snapshot, not with `env/`, because a plain diff cannot tell a live edit from a repo change that is not deployed yet. The dry run also lists what differs from `env/` ("would change"). A target with no snapshot yet (first run) is not checked. For a preserved directory only the files from `env/` are compared, so the app's own files never count.
  - Tools that write to deployed files trigger the check: `:Lazy update` rewrites `nvim/lazy-lock.json`, the Karabiner GUI rewrites `karabiner.json`, `p10k configure` rewrites `.p10k.zsh`.
  - Exception: directories listed in `PRESERVE_DIRS` are overlaid instead of rm+copy, because the app writes its own state there that isn't tracked in the repo. Currently `karabiner` (Karabiner-Elements owns `automatic_backups/` and `assets/`). Stale files in a preserved directory are *not* cleaned up — remove them by hand.
  - Claude Code skills deploy from `env/.claude/skills/` to `~/.claude/skills/`. The copy is scoped one level down, at `skills/`, never at `~/.claude/` — the rm+copy would otherwise wipe settings, auth and per-project state that only live there.
  - `env/.claude/CLAUDE.md` is copied file-by-file to `~/.claude/CLAUDE.md` for the same reason — user-level memory, which Claude Code merges with each project's own `CLAUDE.md`.
  - `gitconfig/.gitconfig` and `gitconfig/.gitconfig-forto` are copied to `~/`. `.gitconfig` includes `~/.gitconfig-forto` for repos under `~/codebase/forto/` (work identity and SSH key).
- `dev-run` — First runs `brew bundle install` on the `Brewfile`, then all executable `run/*.sh` scripts, in sorted name order — so on a new machine `gh`, `claude` and `jq` exist before the scripts that need them. Supports grep filtering: only the matching `brew`/`cask`/`tap` lines go to `brew bundle --file=-`, and only the matching scripts run. The dry run calls `brew bundle check --no-upgrade`, which only reads. Pass `--real` to execute. Each script gets `/dev/null` as stdin, because the loop reads the script list from stdin.
- `dev-remove` — Inverse of `dev-run` for a single tool: uninstalls the Homebrew formula/cask (or global npm package), deletes its `Brewfile` entry with the comment lines directly above it, and deletes the matching `run/*.sh`, so `dev-run` won't reinstall it. Detects formulae with `brew list --formula <name>`, which resolves aliases (`gsed` → `gnu-sed`, `kubectl` → `kubernetes-cli`). Resolves the script by exact `run/<name>.sh` first, then — only for packages not in the `Brewfile` — by grepping `run/` (refuses if that matches more than one); for a `Brewfile` package the grep would hit scripts that merely mention it (`zsh` → `oh-my-zsh.sh`). Warns about config still tracked in `env/` but never deletes it. Pass `--real` to apply.
- `dev-detox` — Weekly cleanup, unrelated to the other three. For each of `~/Desktop`, `~/Downloads` and `~/Documents` it collects the folder's contents into a dated staging folder (`desktop-<weekday>-YYYYMMDD/`, weekday from `LC_ALL=C date +%A`; `-2` suffix on same-day reruns) and trashes that one folder via Finder (`osascript` → `tell application "Finder" to delete`), so the Trash records the origin and Put Back restores the whole pile. Skips hidden files; honours the `KEEP=()` glob list at the top of the script. Pass `--real` to apply.
- `dev-remember` — Also unrelated to the env scripts. Collects the "remember" sections out of the Obsidian journal (`~/codebase/personal/ptx-obsidian-wiki`, path hardcoded) into one chronological page under `3 - areas/3.12 - memories/`, which you then export to PDF from Obsidian. Range defaults to everything; takes a year (`2026`), a month (`2026-09`), or `--from`/`--to`. Never overwrites — a second run writes `memories - 2026 (2).md`. Daily notes are only ever read. Pass `--real` to apply.
  - It matches **three** headings, because the journal's format changed: `## :LiBookOpenCheck: Today I will remember` (current, and it carries a trailing space), plus the June 2025 pair `#### :LiWorkflow: I will remember today because of ....` and `#### :LiNotebookPen: Journal`. A single day can have both legacy sections; they are merged under one date, so in the awk a heading must be tested as an *opener* before it is tested as a terminator, or the second section is swallowed.
  - Most of those headings are empty — the template emits them whether or not anything was written — so a bare run currently yields 21 days out of 315 notes, not 315. The dry run prints that skip count on purpose; without it the output looks broken.
  - `20250624-Tuesday ex.md` is excluded by the strict `^[0-9]{8}-[A-Za-z]+\.md$` filename match. It duplicates a real date, so without the filter that day would get two headings.
  - Image embeds are deliberately **not** rewritten. The page lives in the vault, so `![[name.webp]]` resolves on its own. Count occurrences, not lines — 2025-06-21 puts three embeds on one line.

**`env/`** — Source of truth for all dotfiles:
- `.zshenv` — Read by *every* zsh, not just interactive ones. Puts mise's shims on
  `PATH`, so non-interactive shells (Neovim `:!`, a lazy.nvim `build`, any script) get the
  project's node and corepack's yarn without `mise activate`
- `.zshrc` — Zsh config (Oh My Zsh + Powerlevel10k, fzf, zoxide, `mise activate`)
- `.config/mise/config.toml` — Global mise tools: node 24, terraform, and npm tools (corepack, the Neovim language servers) that stay on `PATH` whatever node a project uses. Enables `.nvmrc` via `idiomatic_version_file_enable_tools` (off by default since mise 2025.10). `mise use -g` edits are lost on the next deploy
- `.tmux.conf` — Tmux config (Gruvbox dark, vim-style splits)
- `.p10k.zsh` — Powerlevel10k prompt theme config
- `.config/nvim/` — Neovim config (lazy.nvim plugin manager, Nord theme)
- `intelephense/` — PHP LSP (Intelephense) license key directory. `licence.txt` is gitignored because the repo is public; never commit it
- `.claude/CLAUDE.md` — User-level Claude Code memory, applied on top of every project's `CLAUDE.md`
- `.claude/skills/` — Claude Code skills (`pr-log` — logs a GitHub PR into the Obsidian work journal; `gpsh` — commits all changes and pushes)

**`Brewfile`** — Every Homebrew formula and cask, each with its comment above it. `brew bundle` upgrades outdated casks like `brew upgrade --cask` does, and skips self-updating ones (`gcloud-cli`, `iterm2`) unless the entry sets `greedy: true`. `brew bundle cleanup --file=Brewfile` (without `--force`, it only lists) shows installed packages that are not in the file.

**`run/`** — Install steps Homebrew cannot do on its own. Each script is idempotent.
  - `claude-plugins.sh` uses no Homebrew. It registers Claude Code marketplaces and installs the plugins from them, because `claude plugin marketplace add` only fetches the catalogue — the plugin still needs `claude plugin install <plugin>@<marketplace>`, and both facts are recorded in `~/.claude/settings.json`, which `dev-env` does not deploy. The marketplace and plugin lists are declared at the top of the script. Entries in `PINNED` (currently the `mattpocock` marketplace and its plugin, and `typescript-lsp`) are installed but never updated, because an update pulls the repo's latest `main`; update them by hand after reviewing the diff. It guards on `command -v claude`, because `brew bundle` may have failed to install the `claude-code` cask. `dev-remove claude-plugins` will not work — there is no such brew package.
  - `claude-settings.sh` uses no Homebrew. It merges the keys declared in `OWNED` at the top of the script into `~/.claude/settings.json` with `jq '. * $owned'`, a recursive merge, so the auth, plugin and per-project keys Claude Code writes there survive. It owns `attribution` (empty `commit` and `pr`, which drops Claude's commit trailer and PR footer). Removing a key from `OWNED` does not remove it from the live file. `dev-remove claude-settings` will not work — there is no such brew package.
  - `gh-extensions.sh` uses no Homebrew. It installs GitHub CLI extensions (`gh extension install <owner>/gh-<name>`), which live in `~/.local/share/gh/extensions` — not deployed by `dev-env`. The extension list is declared at the top of the script. It guards on `command -v gh` (same reason as `claude-plugins.sh`) and on `gh auth status`. Updates use the short name: `gh extension upgrade stack` for `github/gh-stack`. `dev-remove gh-extensions` will not work — there is no such brew package.
  - `mise.sh` runs `mise install` and `mise upgrade` against `env/.config/mise/config.toml` (mise itself comes from the `Brewfile`; via `MISE_GLOBAL_CONFIG_FILE`, so it works before `dev-env` deploys it). That replaces nvm, tfenv (Terraform left homebrew-core after the BUSL relicense, so it comes from mise), the per-version `corepack enable` loop, and the `npm install -g` scripts for the language servers. corepack is the `npm:corepack` tool, not node's bundled copy, because node 25+ no longer bundles it. There is **no `yarn.sh`** — a Homebrew yarn in `/opt/homebrew/bin` beats corepack's shim wherever mise is not active and aborts on a pinned `packageManager`; the script warns if `brew list --formula` shows yarn.
  - `oh-my-zsh.sh` uses no Homebrew. It runs the official Oh My Zsh installer with `KEEP_ZSHRC=yes RUNZSH=no CHSH=no` (so the live `~/.zshrc` from `dev-env` survives), or `$ZSH/tools/upgrade.sh` when it is already there, then clones or `git pull --ff-only`s Powerlevel10k and the three custom plugins `env/.zshrc` loads into `$ZSH_CUSTOM`. `dev-remove oh-my-zsh` will not work.
  - `gitleaks.sh` runs `git config core.hooksPath .githooks` (gitleaks itself comes from the `Brewfile`) for this repo only (never global — that would replace the husky hooks in work repos). The tracked `.githooks/pre-commit` runs `gitleaks git --pre-commit --staged` and blocks commits with secrets. `.gitleaks.toml` adds a path rule for `env/intelephense/`, because a bare licence key matches no default rule. `.gitleaksignore` lists revoked findings by fingerprint so `gitleaks git .` reports only new leaks.
  - `forto-cli.sh` is not in the `Brewfile`. It first runs `brew tap freight-hub/internal`, a private repo, and `brew trust --formula`. Git fetches it through `gh auth git-credential` (set in `gitconfig/.gitconfig`), so the script guards on `command -v gh` and `gh auth status`, like `gh-extensions.sh`. As a `Brewfile` entry, it would fail every `brew bundle` run until `gh auth login` is done.

## Neovim Config Structure

Entry point: `env/.config/nvim/init.lua` → `lua/tomaspavlatka/init.lua`

- `set.lua` — Vim options (relative numbers, 2-space tabs default, 120 col). Per-project indent comes from `.editorconfig`, which Neovim reads natively
- `remap.lua` — Key mappings (leader = Space)
- `lsp.lua` — LSP keybinds and server configs, using native `vim.lsp.config()`/`vim.lsp.enable()` (no nvim-lspconfig, no mason); servers: ts_ls, pyright, eslint, each installed as an `npm:` tool in the mise config. ts_ls finds the project's own typescript from its root; only when there is none in `node_modules` up the tree does `before_init` point it at mise's `npm:typescript`. A project on typescript 7.x (the Go rewrite, no `lib/tsserver.js`) gets `tsgo` instead: the project's own `node_modules/typescript/bin/tsc --lsp --stdio`, not installed by mise. The two `root_dir` functions make sure only one of them attaches. blink.cmp adds its completion capabilities to every server itself (`vim.lsp.config('*')`). eslint's settings are hand-written, modelled on nvim-lspconfig, and `experimental.useFlatConfig` must stay unset or ESLint 10 fails with "doesn't export a FlatESLint class"
- `plugins/` — One file per plugin (telescope, harpoon, oil, treesitter, blink, conform, trouble, fugitive, cloak, colors, markdown-preview)

## Conventions

- A Homebrew formula or cask is one `brew "…"` / `cask "…"` line in the `Brewfile`, with a comment above it. Formulae and casks each stay in sorted order, one blank line between entries
- A script goes in `run/` only for steps Homebrew cannot do. Name it after the package it belongs to (`mise.sh`), so `dev-remove <package>` finds it
- All install scripts must be idempotent (check before install/upgrade)
- Dotfiles are stored in `env/` mirroring their home directory path
- All five scripts default to dry run; `--real` applies
