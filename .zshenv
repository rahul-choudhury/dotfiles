export HOMEBREW_NO_ENV_HINTS=1
export SHELL_SESSIONS_DISABLE=1

export VISUAL=nvim
export EDITOR=nvim

typeset -U path PATH
path=($HOME/.local/bin $HOME/.bun/bin /opt/homebrew/opt/libpq/bin $path)
export PATH

# Vite+ bin (https://viteplus.dev)
. "/Users/rahul/.config/vite-plus/env"
