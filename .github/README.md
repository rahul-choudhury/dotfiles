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
| `.config/yadm/setup.sh` | sets up a new Mac or Linux machine from scratch |

## Set up a new machine

```sh
curl -fsSL https://rchoudhury.dev/setup | bash
```

Run it as your normal user, not root; it asks for sudo where it needs it. It works on macOS and on dnf-based Linux (Oracle Linux, RHEL, Rocky or Alma 9+), on arm64 or x86_64, and is safe to run again.

Both systems get:

- yadm, then these dotfiles (files they replace are moved to `~/.pre-yadm-backup-<date>`)
- zsh as the login shell
- [Vite+](https://viteplus.dev) with Node, bun and pnpm, plus the global language servers and CLIs
- Rust, then the Neovim plugins and treesitter parsers
- Rex's terminal type (`xterm-rex`), when `rex` is installed; on Linux also system-wide, so `sudo` programs work

On macOS it installs Homebrew (with the Xcode Command Line Tools) and everything in `.Brewfile`.

On Linux, where there's no Homebrew, it installs the rest at pinned versions:

- powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting and fzf
- delta, ripgrep, StyLua, Neovim, Go and gopls, and the tree-sitter CLI
- Podman with a `docker` command, its Docker-compatible socket (`DOCKER_HOST`), and Docker Compose

Versions are set at the top of the script.
