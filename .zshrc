eval "$(/opt/homebrew/bin/brew shellenv)"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set here because macOS's /etc/zshrc overrides values from .zshenv.
HISTSIZE=50000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS

KEYTIMEOUT=1

# Ctrl+R: search history in Rex's picker, or with zsh's own search elsewhere.
if [[ $TERM_PROGRAM == rex ]]; then
  function rex-history {
    local n=$(rex do history entries="$(fc -rl 1 | head -2000)" 2>/dev/null)
    [[ -n $n ]] && BUFFER=$history[$n] CURSOR=$#BUFFER
    zle reset-prompt
  }
  zle -N rex-history
  bindkey '^R' rex-history
  bindkey -M vicmd '^R' rex-history
else
  bindkey '^R' history-incremental-search-backward
fi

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

function vi-yank-pbcopy {
    zle vi-yank
    echo "$CUTBUFFER" | pbcopy -i
}
zle -N vi-yank-pbcopy

bindkey -M vicmd 'y' vi-yank-pbcopy

source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

bindkey '^ ' autosuggest-accept

source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
source "$HOME/.p10k.zsh"

# bun completions
[ -s "/Users/rahul/.bun/_bun" ] && source "/Users/rahul/.bun/_bun"

. "$HOME/.cargo/env"

# Vite+ bin (https://viteplus.dev)
. "/Users/rahul/.config/vite-plus/env"
