export HOMEBREW_NO_ENV_HINTS=1
export SHELL_SESSIONS_DISABLE=1

export FNM_COREPACK_ENABLED=true

export VISUAL=nvim
export EDITOR=nvim

export KEYTIMEOUT=1

typeset -U path PATH
path=($HOME/.local/bin $HOME/.bun/bin $path)
export PATH
