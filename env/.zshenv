# Read by every zsh, interactive or not. .zshrc - which runs `mise activate` - is
# sourced only by interactive shells, so Neovim's :!, a lazy.nvim build or any
# plain script would get no mise node. A project pinning "packageManager": "yarn@4"
# then falls through to whatever yarn is on the system PATH and aborts.
#
# mise's shims resolve the tool version per directory on each call, so they need
# no hook. A plain PATH entry instead of `mise activate --shims` saves a subprocess.
#
# Login shells run /usr/libexec/path_helper (via /etc/zprofile) after this file
# and it demotes the entry below /opt/homebrew/bin - harmless, because .zshrc's
# `mise activate` puts the tool directories in front again later.
export PATH="$HOME/.local/share/mise/shims:$PATH"
