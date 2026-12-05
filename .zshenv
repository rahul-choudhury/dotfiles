export HOMEBREW_NO_ENV_HINTS=1
export SHELL_SESSIONS_DISABLE=1

export FNM_COREPACK_ENABLED=true

export VISUAL=vim
export EDITOR=vim

export KEYTIMEOUT=1

typeset -U path PATH
path=($HOME/.local/bin $HOME/.bun/bin $path)
export PATH
