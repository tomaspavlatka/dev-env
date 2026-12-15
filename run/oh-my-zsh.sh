#!/bin/sh

# Oh My Zsh, plus the theme and custom plugins that env/.zshrc loads. None of them
# is a Homebrew package: Oh My Zsh comes from its official installer, the rest are
# git clones into $ZSH_CUSTOM.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"

if [ -d "$ZSH" ]; then
  echo "oh-my-zsh is already installed. Attempting to update..."
  zsh "$ZSH/tools/upgrade.sh"
else
  echo "oh-my-zsh is not installed. Installing..."
  # KEEP_ZSHRC: the live ~/.zshrc is deployed by dev-env, the installer must not
  # replace it. RUNZSH/CHSH: do not start a new shell or prompt for chsh.
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# <directory under $ZSH_CUSTOM> <git URL>
while read -r dir url; do
  if [ -d "$ZSH_CUSTOM/$dir/.git" ]; then
    echo "$dir is already installed. Attempting to update..."
    git -C "$ZSH_CUSTOM/$dir" pull --ff-only
  else
    echo "$dir is not installed. Installing..."
    git clone --depth=1 "$url" "$ZSH_CUSTOM/$dir"
  fi
done <<LIST
themes/powerlevel10k https://github.com/romkatv/powerlevel10k.git
plugins/zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions
plugins/zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting.git
plugins/zsh-history-substring-search https://github.com/zsh-users/zsh-history-substring-search
LIST
