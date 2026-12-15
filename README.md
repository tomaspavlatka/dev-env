# Tomas Pavlatka Dev Environment

## Basics
- iTerm2 theme: https://github.com/nordtheme/iterm2
- Font: https://www.jetbrains.com/lp/mono/#how-to-install

Inspired by https://github.com/bcampolo/nvim-starter-kit/tree/java

## iTerm2 key settings

These are GUI-only settings — nothing in this repo deploys them, and a fresh
macOS install will not have them.

### Option+Backspace (delete word)

By default iTerm2 sets **Option Key Sends: Normal**, which means macOS eats
Option as the compose/special-character modifier and the terminal never sees
it. Option+Backspace then does nothing in Claude Code, Neovim's command line,
or any readline-style prompt.

Fix: **iTerm2 → Settings → Profiles → Keys → General → Left Option key: `Esc+`**
(same for Right Option if you use it). Option+Backspace now sends `ESC DEL`,
the word-delete sequence.

Check the current value with:

```bash
defaults read com.googlecode.iterm2 "New Bookmarks" | grep -i "Option Key"
# 0 = Normal (broken), 2 = Esc+ (what you want)
```

Do **not** fix this with `defaults write` while iTerm2 is running — it keeps
prefs in memory and rewrites the plist on quit, clobbering the change.

Fallbacks that work regardless: `Ctrl+W` deletes the word before the cursor,
`Ctrl+U` clears the line.

**Gotcha:** `env/.config/karabiner/karabiner.json` swaps `left_command` and
`left_option` on the external keyboard (vendor 52468 / product 1779). On that
keyboard the physical key in the **Cmd** position is the one emitting Option,
so that's the one to press with Backspace.

### Option+Left / Option+Right (move by word)

Karabiner maps **Hyper+w / Hyper+e** (Caps Lock held) to `Option+Left` /
`Option+Right` — W sits left of E, the same positional logic as `hjkl`. That is
the correct macOS word-motion chord and works in every GUI app, but inside
iTerm2 it moves only **one character** unless the profile has key mappings for
the arrows.

Reason: `Option Key Sends: Esc+` only prefixes `ESC` to whatever the key
normally sends. Arrow keys already send escape sequences, so Option+Left
becomes `ESC` `ESC [ D` — readline (zsh, Claude Code, Neovim's cmdline) drops
the stray `ESC` and acts on the plain left-arrow. Word motion needs `ESC b`
(and `ESC f` for forward), which is a *key mapping*, not a modifier setting.

Fix: **iTerm2 → Settings → Profiles → Keys → Key Mappings → Presets… →
Natural Text Editing**. That adds the arrow mappings (`⌥←` → `ESC b`, `⌥→` →
`ESC f`, plus `⌘←/⌘→` for line start/end and `⌥⌫` for delete-word).

Check whether the preset is applied:

```bash
defaults read com.googlecode.iterm2 "New Bookmarks" | grep -c "0xf702"
# 0 = no key mappings (Hyper+w moves one char), >0 = preset applied
```

Same `defaults write` caveat as above — apply it in the GUI, not the plist.

Fallbacks that work regardless: `Ctrl+B`/`Ctrl+F` move one char, `Alt+B`/`Alt+F`
move one word (these are what `ESC b`/`ESC f` are).

## Obsidian and the Hyper word motions

Same symptom as the iTerm2 case above, different cause — worth knowing because
it looks identical from the keyboard.

The vault at `~/codebase/personal/ptx-obsidian-wiki` runs with
`"vimMode": true` (`.obsidian/app.json`) plus the `obsidian-vimrc-support`
plugin. Vim mode installs the CodeMirror vim keymap at highest precedence, and
that keymap has no `<A-Left>`/`<A-Right>` entry — so in **normal and visual
mode** the Option modifier is dropped and Hyper+w/e degrades to a plain
`<Left>`/`<Right>`, one character at a time.

**Insert mode is unaffected**: vim passes keys it does not handle down to
CodeMirror's `standardKeymap`, which binds `Alt-ArrowLeft` → `cursorGroupLeft`.

Fix lives in the vault's `.obsidian.vimrc` (that repo, not this one — `dev-env`
does not deploy it):

```vim
nnoremap <A-Left> b
nnoremap <A-Right> w
vnoremap <A-Left> b
vnoremap <A-Right> w
```

Reload with the **Vimrc Support: Reload vimrc** command, or `Cmd+R`.

Native `b` / `w` / `e` still work in normal mode regardless — the mapping only
matters if you want the one chord to behave the same everywhere.

## Prerequisites

`dev-env` and `dev-run` assume a machine that is already bootstrapped. On a
fresh macOS install, do all of this *before* running them.

### 1. Xcode Command Line Tools

```bash
xcode-select --install
```

Gives you `git` and a C compiler. Homebrew needs it, and so does Neovim's
treesitter (`:TSUpdate` compiles parsers).

### 2. Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Every script in `run/` calls `brew` without checking that it exists.

### 3. SSH keys + clone to the exact path

`dev-env` hardcodes `DEV_ENV=$HOME/codebase/personal/dev-env`, so the repo has
to live there.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_personal
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_forto
# add both public keys to the matching GitHub accounts

mkdir -p ~/codebase/personal
git clone git@github.com:tomaspavlatka/dev-env.git ~/codebase/personal/dev-env
chmod +x ~/codebase/personal/dev-env/dev-env ~/codebase/personal/dev-env/dev-run \
         ~/codebase/personal/dev-env/dev-remove ~/codebase/personal/dev-env/dev-detox \
         ~/codebase/personal/dev-env/dev-remember ~/codebase/personal/dev-env/run/*.sh
```

`dev-run` only picks up scripts with the executable bit (`find -perm +111`).

### 4. Oh My Zsh + theme + plugins

`.zshrc` sources `$ZSH/oh-my-zsh.sh` and names four things that nothing in this
repo installs. Without them the shell is broken after `./dev-env --real`.

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git          $ZSH_CUSTOM/themes/powerlevel10k
git clone https://github.com/zsh-users/zsh-autosuggestions.git            $ZSH_CUSTOM/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git        $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-history-substring-search.git   $ZSH_CUSTOM/plugins/zsh-history-substring-search
```

The `git` and `kubectl` plugins ship with Oh My Zsh — no action needed.

### 5. A Nerd Font

Powerlevel10k needs one (`.p10k.zsh` was generated with the `nerdfont-v3`
wizard option). Currently installed: **FiraMono Nerd Font**. Install the font,
then set it as the iTerm2 profile font and import the Nord theme linked above.

### 6. `~/.config` must exist

```bash
mkdir -p ~/.config
```

`dev-env` does `cp -r ./nvim $XDG_CONFIG_HOME` with no `mkdir` first.

## After `./dev-env --real` and `./dev-run --real`

These are still manual — `dev-env` only deploys `env/.config/*` and
`env/.claude/skills/*` plus `.zshrc`, `.p10k.zsh` and `.tmux.conf`.

- **Git config** — copy it into place yourself:
  ```bash
  cp gitconfig/.gitconfig      ~/.gitconfig
  cp gitconfig/.gitconfig-work ~/.gitconfig-work
  ```
  `~/.gitconfig` includes `~/.gitconfig-work` for `~/codebase/forto/`, so both
  files are needed.
- **GitHub CLI login** — run `gh auth login`. `.gitconfig`'s credential helper
  needs it, and `run/forto-cli.sh` skips itself until it is done (its tap is
  private), so re-run `./dev-run forto-cli --real` afterwards.
- **Intelephense licence** — `env/intelephense/licence.txt` is gitignored (the
  repo is public), so put the key there by hand first. It is not deployed:
  ```bash
  mkdir -p ~/intelephense && cp env/intelephense/licence.txt ~/intelephense/
  ```
- **Neovim first launch** — opening `nvim` clones lazy.nvim and builds plugins
  (needs network + git). markdown-preview runs `yarn install` at build time, and
  the only yarn on this machine is corepack's shim inside an nvm node — so
  `nvm install --lts` and `./dev-run corepack --real` have to come first.
- **pyright** — configured in `lua/tomaspavlatka/plugins/mason.lua` but never
  installed by anything. Run `:MasonInstall pyright` in Neovim (needs Python).
  The TypeScript server is covered by `run/typescript.sh`.
- **macOS privacy approvals** — Karabiner-Elements needs Input Monitoring and
  its driver extension approved; MonitorControl needs Accessibility.

## Claude Code plugins

`run/claude-plugins.sh` installs them. It touches no Homebrew package, and it
exists because the state it manages lives
in `~/.claude/settings.json` — a file `dev-env` deliberately does not deploy,
since it also holds auth and per-project data.

**The trap:** `claude plugin marketplace add <owner>/<repo>` only registers the
catalogue. It installs nothing. The skills stay invisible until you also run:

```bash
claude plugin install <plugin>@<marketplace>
```

Check what is actually live:

```bash
claude plugin marketplace list   # catalogues registered
claude plugin list               # plugins installed + enabled
```

To add one, put the marketplace in `MARKETPLACES` and the plugin in `PLUGINS`
at the top of the script, then `./dev-run claude-plugins --real`. Re-running is
safe — it updates whatever is already there.

Currently installed:

- `mattpocock-skills@mattpocock` (`mattpocock/skills`) — engineering skills:
  tdd, code-review, grilling, domain-modeling and ~20 more.
- `typescript-lsp@claude-plugins-official`

Plugin skills are namespaced, so `mattpocock-skills:code-review` and the
built-in `code-review` coexist. Say which one you mean.

Skills in `env/.claude/skills/` are a separate mechanism — those `dev-env`
copies straight to `~/.claude/skills/`, no plugin involved.

## Claude Code settings

`run/claude-settings.sh` merges the keys it declares in `OWNED` into
`~/.claude/settings.json` and leaves every other key in place. It owns
`attribution`: empty `commit` and `pr` strings stop Claude Code adding the
`Co-Authored-By` trailer to commits and the "Generated with Claude Code" line
to PR descriptions.

```bash
./dev-run claude-settings --real
```

Taking a key out of `OWNED` does not delete it from the live file. Remove it
there by hand.

## GitHub CLI extensions

`run/gh-extensions.sh` installs them. `gh extension install` clones into
`~/.local/share/gh/extensions`, which `dev-env` does not deploy, so the script is
the only record. Run `gh auth login` first; the script skips itself until `gh`
is logged in.

To add one, put `<owner>/gh-<name>` in `EXTENSIONS` at the top of the script,
then `./dev-run gh-extensions --real`. Re-running is safe — it upgrades whatever
is already there.

Check what is actually live:

```bash
gh extension list
```

Currently installed:

- `github/gh-stack` — stacked pull requests (`gh stack init`, `add`, `submit`, `sync`).

## Friday digital detox

`./dev-detox` clears out `~/Desktop`, `~/Downloads` and `~/Documents`.

```bash
./dev-detox                   # dry run: lists every file it would remove
./dev-detox --real            # move it all to the Trash
./dev-detox downloads --real  # just one folder
```

Each folder is first collected into a dated staging folder, then that single
folder is trashed:

```
Trash/
  desktop-saturday-20260912/
  downloads-saturday-20260912/
  documents-saturday-20260912/
```

The weekday comes from `date`, so it reflects the day you actually ran it (and
is always English, regardless of system locale).

So the Trash tells you where every pile came from, and dragging one folder back
out restores that whole day's worth of one location.

It goes through Finder, so each folder keeps its **Put Back** entry and stays
restorable until you empty the Trash. Nothing is `rm`'d. Set Finder → Settings →
Advanced → *Remove items from the Trash after 30 days* if you want the space
back automatically.

- Hidden files (`.DS_Store`, `.localized`) are never touched.
- To protect something permanently, add a glob to `KEEP=()` at the top of the
  script, e.g. `KEEP=("taxes*" "*.kdbx")`.
- Running twice on the same day is safe — the second staging folder gets a `-2`
  suffix rather than colliding.
- First `--real` run prompts for Automation access to Finder (System Settings →
  Privacy & Security → Automation). Without it the script stops with an error
  rather than deleting anything.

## Journal memories

`./dev-remember` collects the "remember" sections out of the Obsidian journal into one
chronological page you can print.

```bash
./dev-remember                 # dry run: lists the days it would collect
./dev-remember --real          # write "memories - all.md"
./dev-remember 2026 --real     # one year
./dev-remember 2026-09 --real  # one month
./dev-remember --from 2025-06-01 --to 2025-06-30 --real
```

The page lands in `3 - areas/3.12 - memories/` in the vault, one `## Monday, 5 January 2026`
heading per day, oldest first. To print it: open it in Obsidian and use **Export to PDF**
(`.obsidian/app.json` already pins Letter, zero margin, filename included). There is no pandoc
or LaTeX involved — Obsidian does the conversion.

```
3 - areas/3.12 - memories/
  memories - all.md
  memories - 2026.md
  memories - 2025-06-01 to 2025-06-30.md
```

- **Most days are skipped, and that is correct.** The daily template writes the heading whether
  or not you put anything under it, so of 315 notes only 21 currently hold a memory. The dry run
  prints the skip count so the small number does not look like a bug.
- **Three headings are recognised**, because the journal's format changed. The current
  `## :LiBookOpenCheck: Today I will remember`, plus the June 2025 pair
  `#### :LiWorkflow: I will remember today because of ....` and `#### :LiNotebookPen: Journal`.
  Days that have both legacy sections get them merged under one date, bullets first.
- **Nothing is ever overwritten.** A second run for the same range writes
  `memories - 2026 (2).md` beside the first.
- **Daily notes are only ever read.** The script does not commit either — obsidian-git does that
  on its own.
- **Photos come through as Obsidian embeds**, not copies. That means the page renders correctly
  inside the vault and nowhere else; the raw `.md` is not portable on its own. Export the PDF if
  you want something you can send.
- Future-dated notes are included if they have content. `--to $(date +%F)` excludes them.

## Optional

`.zshrc` picks these up if present, and silently skips them if not — none are
installed by this repo:

- Google Cloud SDK (`~/codebase/google-cloud-sdk`)
