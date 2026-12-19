export HOMEBREW_NO_ENV_HINTS=1
export SHELL_SESSIONS_DISABLE=1

export VISUAL=nvim
export EDITOR=nvim

typeset -U path PATH
extra_path=($HOME/.local/bin $HOME/.bun/bin)
[[ $OSTYPE == darwin* ]] && extra_path+=(/opt/homebrew/opt/libpq/bin)
path=($extra_path $path)
unset extra_path
export PATH

# Vite+ bin (https://viteplus.dev)
[[ -r "$HOME/.config/vite-plus/env" ]] && . "$HOME/.config/vite-plus/env"
