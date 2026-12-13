export HOMEBREW_NO_ENV_HINTS=1
export SHELL_SESSIONS_DISABLE=1

export VISUAL=nvim
export EDITOR=nvim

typeset -U path PATH
path=($HOME/.local/bin $HOME/.bun/bin $path)
export PATH
