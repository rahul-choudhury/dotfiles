# dotfiles

My shell, editor and git setup, managed with [yadm](https://yadm.io). The same files work on macOS and Linux; anything specific to one system is behind an OS check.

## What's here

| Path | What it is |
| --- | --- |
| `.zshenv`, `.zshrc` | zsh: vi mode, history, completion, fzf, autosuggestions, syntax highlighting |
| `.p10k.zsh` | [powerlevel10k](https://github.com/romkatv/powerlevel10k) prompt |
| `.config/nvim/` | Neovim 0.13 config, plugins pinned in `nvim-pack-lock.json` |
| `.config/git/` | git config (delta as the pager, zdiff3 conflicts) and global ignores |
| `.config/zed/` | Zed settings and the Rex theme |
| `.pi/agent/` | pi keybindings |
| `.Brewfile` | Homebrew packages and apps for the Mac |
| `.config/yadm/setup-linux.sh` | sets up a Linux dev machine from scratch |

## Set up a Linux machine

```sh
curl -fsSL https://rchoudhury.dev/setup | bash
```

Run it as your normal user, not root. It needs a dnf-based distro (Oracle Linux, RHEL, Rocky or Alma 9+) on arm64 or x86_64, and uses sudo for system packages. It installs, at pinned versions:

- zsh as the login shell, with powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting and fzf
- yadm, then these dotfiles (files they replace are moved to `~/.pre-yadm-backup-<date>`)
- delta, ripgrep, StyLua
- [Vite+](https://viteplus.dev) with Node, bun and pnpm, plus the global language servers and CLIs
- Neovim, Go and gopls, Rust and the tree-sitter CLI, then the Neovim plugins and parsers
- Podman with a `docker` command, its Docker-compatible socket (`DOCKER_HOST`), and Docker Compose

It's safe to run again; anything already at the pinned version is skipped. Versions are set at the top of the script.

## Set up a Mac

```sh
brew install yadm
yadm clone git@github.com:rahul-choudhury/dotfiles.git
brew bundle --global
curl -fsSL https://vite.plus | bash
```

Then install the global packages with `vp install -g` (see `VP_GLOBAL_PACKAGES` in the Linux script) and open Neovim once to install its plugins.
