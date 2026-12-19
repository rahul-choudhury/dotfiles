if [[ $OSTYPE == darwin* ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
  ZSH_PLUGIN_DIR="$HOMEBREW_PREFIX/share"
else
  ZSH_PLUGIN_DIR="$HOME/.local/share/zsh"
fi

(( $+commands[fzf] )) && source <(fzf --zsh)

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set here because macOS's /etc/zshrc overrides values from .zshenv.
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS

KEYTIMEOUT=1

autoload -Uz compinit
compinit

zstyle ':completion:*' use-cache on
zstyle ':completion:*' menu select
zstyle ':completion:*' rehash true

alias vim=nvim
alias ls='ls --color=auto'
alias ll='ls -lAhsF --color=auto'

# Save links to read later, or open the list when given none.
later() {
  local file=~/read-later/read-later.md url
  (( $# )) || { ${=EDITOR} $file; return }
  for url; do
    grep -qxF -e "- [ ] $url" -e "- [x] $url" $file || echo "- [ ] $url" >> $file
  done
}

if [[ $OSTYPE == darwin* ]]; then
  gp() {
    COOLIFY_TOKEN="$(security find-generic-password -a "$USER" -s gp-coolify-token -w)" \
      GP_GITHUB_APP_UUID="$(security find-generic-password -a "$USER" -s gp-github-app-uuid -w)" \
      command gp "$@"
  }
fi

clipcopy() {
  if [[ $OSTYPE == darwin* ]]; then
    pbcopy -i
  else
    printf '\e]52;c;%s\a' "$(base64 | tr -d '\n')" > /dev/tty
  fi
}

function vi-yank-clipboard {
    zle vi-yank
    echo "$CUTBUFFER" | clipcopy
}
zle -N vi-yank-clipboard

bindkey -M vicmd 'y' vi-yank-clipboard

source "$ZSH_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$ZSH_PLUGIN_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

bindkey '^ ' autosuggest-accept

source "$ZSH_PLUGIN_DIR/powerlevel10k/powerlevel10k.zsh-theme"
source "$HOME/.p10k.zsh"

# bun completions
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"

[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# Vite+ bin (https://viteplus.dev)
[[ -r "$HOME/.config/vite-plus/env" ]] && . "$HOME/.config/vite-plus/env"
