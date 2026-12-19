#!/usr/bin/env bash
# Set up a dev machine: zsh, dotfiles, and the toolchain.
#   macOS: Homebrew, then everything in .Brewfile.
#   Linux: dnf-based distros (Oracle Linux, RHEL, Rocky, Alma 9+), on arm64 or x86_64.
# Run it as your normal user; it asks for sudo where it needs it.
# Safe to run again: anything already installed (at the pinned version on Linux) is skipped.
set -euo pipefail

# Linux versions; on macOS these tools come from .Brewfile.
FZF_VERSION=0.76.0
YADM_VERSION=3.5.0
DELTA_VERSION=0.25.0
RIPGREP_VERSION=16.0.0
STYLUA_VERSION=2.7.0
NEOVIM_VERSION=0.13.0
GO_VERSION=1.27.5
GOPLS_VERSION=v0.25.0
TREE_SITTER_VERSION=0.27.3
COMPOSE_VERSION=5.8.1
# Both systems.
NODE_VERSION=26.15.1
VP_GLOBAL_PACKAGES=(
  @tailwindcss/language-server@0.16.0
  @vtsls/language-server@0.3.0
  agent-browser@0.45.1
  css-variables-language-server@2.8.4
  neon@9.22.1
  vscode-langservers-extracted@4.10.0
)
DOTFILES_HTTPS=https://github.com/rahul-choudhury/dotfiles.git
DOTFILES_SSH=git@github.com:rahul-choudhury/dotfiles.git

BIN=$HOME/.local/bin
OPT=$HOME/.local/opt
ZSH_PLUGINS=$HOME/.local/share/zsh
mkdir -p "$BIN"
export PATH=$BIN:$HOME/.cargo/bin:$HOME/.local/share/vite-plus/bin:$PATH

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
skip() { printf '    already installed: %s\n' "$*"; }
# has CMD TEXT: CMD exists and its --version output contains TEXT.
has() { command -v "$1" >/dev/null 2>&1 && "$1" --version 2>/dev/null | grep -qF "$2"; }
sha256_check() { echo "$1  $2" | sha256sum -c --quiet -; }

USER=${USER:-$(id -un)}
[[ $EUID -ne 0 ]] || { echo "Run this as your normal user, not root." >&2; exit 1; }

case $(uname -m) in
  aarch64 | arm64) GOARCH=arm64; RUSTARCH=aarch64 ;;
  x86_64) GOARCH=amd64; RUSTARCH=x86_64 ;;
  *) echo "Unsupported CPU: $(uname -m)" >&2; exit 1 ;;
esac

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

clone_dotfiles() {
  if yadm rev-parse --git-dir >/dev/null 2>&1; then skip "dotfiles (already cloned)"; return; fi
  # Move files the dotfiles would replace out of the way, so the clone can write them.
  git clone -q --bare "$DOTFILES_HTTPS" "$TMP/dotfiles.git"
  local backup f
  backup=$HOME/.pre-yadm-backup-$(date +%Y%m%d%H%M%S)
  while IFS= read -r f; do
    if [[ -e $HOME/$f || -L $HOME/$f ]]; then
      mkdir -p "$backup/$(dirname "$f")" && mv "$HOME/$f" "$backup/$f"
      echo "    moved existing ~/$f to $backup"
    fi
  done < <(git --git-dir "$TMP/dotfiles.git" ls-tree -r --name-only HEAD)
  yadm clone --no-bootstrap "$DOTFILES_HTTPS"
  # Cloned over HTTPS so no key is needed; push over SSH once a GitHub key is set up.
  yadm remote set-url --push origin "$DOTFILES_SSH"
}

setup_macos() {
  step "sudo"
  # Ask once up front, then keep it fresh while Homebrew and casks need it.
  sudo -v
  while sudo -n true 2>/dev/null; do sleep 50; kill -0 $$ 2>/dev/null || exit; done &

  step "Homebrew"
  if command -v brew >/dev/null || [[ -x /opt/homebrew/bin/brew || -x /usr/local/bin/brew ]]; then skip brew; else
    # Also installs the Xcode Command Line Tools (git, a C compiler).
    NONINTERACTIVE=1 bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  if [[ -x /opt/homebrew/bin/brew ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"; else eval "$(/usr/local/bin/brew shellenv)"; fi

  step "yadm and dotfiles"
  if command -v yadm >/dev/null; then skip yadm; else brew install -q yadm; fi
  clone_dotfiles

  step "Brewfile"
  brew bundle --global ||
    echo "    some Brewfile items failed; the rest of the setup continues. Retry with: brew bundle --global"

  step "Login shell"
  if [[ $(dscl . -read "/Users/$USER" UserShell) == */zsh ]]; then skip "zsh is the login shell"; else
    sudo chsh -s /bin/zsh "$USER"
  fi
}

setup_linux() {
  command -v dnf >/dev/null || { echo "This script needs dnf (Oracle Linux, RHEL, Rocky, Alma)." >&2; exit 1; }
  mkdir -p "$OPT" "$ZSH_PLUGINS"

  step "System packages"
  sudo dnf install -y -q zsh git gcc gcc-c++ make curl file procps-ng tar unzip gzip python3

  step "zsh plugins"
  local repo dir f r url sum
  for repo in romkatv/powerlevel10k zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting; do
    dir=$ZSH_PLUGINS/${repo#*/}
    if [[ -d $dir/.git ]]; then
      git -C "$dir" pull -q --ff-only && skip "${repo#*/} (pulled)"
    else
      git clone -q --depth 1 "https://github.com/$repo.git" "$dir"
    fi
  done

  step "fzf $FZF_VERSION"
  if has fzf "$FZF_VERSION"; then skip fzf; else
    f=fzf-$FZF_VERSION-linux_$GOARCH.tar.gz
    curl -fsSL -o "$TMP/$f" "https://github.com/junegunn/fzf/releases/download/v$FZF_VERSION/$f"
    sum=$(curl -fsSL "https://github.com/junegunn/fzf/releases/download/v$FZF_VERSION/fzf_${FZF_VERSION}_checksums.txt" | awk -v f="$f" '$2 == f {print $1}')
    (cd "$TMP" && sha256_check "$sum" "$f")
    tar -xzf "$TMP/$f" -C "$TMP" && install -m 755 "$TMP/fzf" "$BIN/fzf"
  fi

  step "Login shell"
  if [[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]]; then skip "zsh is the login shell"; else
    sudo usermod -s "$(command -v zsh)" "$USER"
  fi

  step "yadm $YADM_VERSION and dotfiles"
  if has yadm "$YADM_VERSION"; then skip yadm; else
    curl -fsSL -o "$BIN/yadm" "https://github.com/yadm-dev/yadm/raw/$YADM_VERSION/yadm"
    chmod 755 "$BIN/yadm"
  fi
  clone_dotfiles

  step "delta $DELTA_VERSION"
  if has delta "$DELTA_VERSION"; then skip delta; else
    f=delta-$DELTA_VERSION-$RUSTARCH-unknown-linux-gnu
    curl -fsSL "https://github.com/dandavison/delta/releases/download/$DELTA_VERSION/$f.tar.gz" | tar -xz -C "$TMP"
    install -m 755 "$TMP/$f/delta" "$BIN/delta"
  fi

  step "Neovim $NEOVIM_VERSION"
  if has nvim "v$NEOVIM_VERSION"; then skip nvim; else
    f=nvim-linux-$( [[ $GOARCH == arm64 ]] && echo arm64 || echo x86_64 ).tar.gz
    curl -fsSL -o "$TMP/$f" "https://github.com/neovim/neovim/releases/download/v$NEOVIM_VERSION/$f"
    # The release has no checksum file; GitHub records each file's sha256.
    sum=$(curl -fsSL "https://api.github.com/repos/neovim/neovim/releases/tags/v$NEOVIM_VERSION" |
      python3 -c 'import json,sys; print(next(a["digest"] for a in json.load(sys.stdin)["assets"] if a["name"] == sys.argv[1]).split(":")[1])' "$f")
    (cd "$TMP" && sha256_check "$sum" "$f")
    rm -rf "$OPT/${f%.tar.gz}" && tar -xzf "$TMP/$f" -C "$OPT"
    ln -sf "$OPT/${f%.tar.gz}/bin/nvim" "$BIN/nvim"
  fi

  step "ripgrep $RIPGREP_VERSION"
  if has rg "$RIPGREP_VERSION"; then skip ripgrep; else
    r=ripgrep-$RIPGREP_VERSION-$RUSTARCH-unknown-linux-gnu
    url=https://github.com/BurntSushi/ripgrep/releases/download/$RIPGREP_VERSION/$r.tar.gz
    curl -fsSL -o "$TMP/$r.tar.gz" "$url"
    (cd "$TMP" && sha256_check "$(curl -fsSL "$url.sha256" | awk '{print $1}')" "$r.tar.gz")
    tar -xzf "$TMP/$r.tar.gz" -C "$TMP" && install -m 755 "$TMP/$r/rg" "$BIN/rg"
  fi

  step "StyLua $STYLUA_VERSION"
  if has stylua "$STYLUA_VERSION"; then skip stylua; else
    curl -fsSL -o "$TMP/stylua.zip" "https://github.com/JohnnyMorganz/StyLua/releases/download/v$STYLUA_VERSION/stylua-linux-$RUSTARCH.zip"
    unzip -oq "$TMP/stylua.zip" -d "$TMP" && install -m 755 "$TMP/stylua" "$BIN/stylua"
  fi

  step "Go $GO_VERSION and gopls $GOPLS_VERSION"
  if command -v go >/dev/null && go version | grep -qF "go$GO_VERSION "; then skip go; else
    f=go$GO_VERSION.linux-$GOARCH.tar.gz
    curl -fsSL -o "$TMP/$f" "https://go.dev/dl/$f"
    sum=$(curl -fsSL 'https://go.dev/dl/?mode=json&include=all' |
      python3 -c 'import json,sys; print(next(f["sha256"] for r in json.load(sys.stdin) for f in r["files"] if f["filename"] == sys.argv[1]))' "$f")
    (cd "$TMP" && sha256_check "$sum" "$f")
    rm -rf "$OPT/go" && tar -xzf "$TMP/$f" -C "$OPT"
    ln -sf "$OPT/go/bin/go" "$BIN/go" && ln -sf "$OPT/go/bin/gofmt" "$BIN/gofmt"
  fi
  if command -v gopls >/dev/null && gopls version | grep -qF "$GOPLS_VERSION"; then skip gopls; else
    GOBIN=$BIN go install "golang.org/x/tools/gopls@$GOPLS_VERSION"
  fi
}

setup_linux_late() {
  local f url
  # The prebuilt tree-sitter needs glibc 2.39, newer than EL9's, so build it.
  step "tree-sitter CLI $TREE_SITTER_VERSION"
  if has tree-sitter "$TREE_SITTER_VERSION"; then skip tree-sitter; else
    cargo install --locked "tree-sitter-cli@$TREE_SITTER_VERSION"
  fi

  step "Podman with Docker compatibility, and Docker Compose $COMPOSE_VERSION"
  sudo dnf install -y -q podman podman-docker
  sudo touch /etc/containers/nodocker  # silences podman-docker's notice on every `docker` run
  # .zshenv points DOCKER_HOST at this socket, for tools that talk to Docker's API.
  # Lingering keeps it running without a login session.
  if ! { sudo loginctl enable-linger "$USER" && systemctl --user enable --now podman.socket; } 2>/dev/null; then
    echo "    no systemd here; on a real machine run: sudo loginctl enable-linger $USER && systemctl --user enable --now podman.socket"
  fi
  if has docker-compose "v$COMPOSE_VERSION"; then skip docker-compose; else
    f=docker-compose-linux-$RUSTARCH
    url=https://github.com/docker/compose/releases/download/v$COMPOSE_VERSION/$f
    curl -fsSL -o "$TMP/$f" "$url"
    (cd "$TMP" && sha256_check "$(curl -fsSL "$url.sha256" | awk '{print $1}')" "$f")
    install -m 755 "$TMP/$f" "$BIN/docker-compose"
  fi
}

case $(uname -s) in
  Darwin) setup_macos ;;
  Linux) setup_linux ;;
  *) echo "Unsupported system: $(uname -s)" >&2; exit 1 ;;
esac

step "Vite+ (Node $NODE_VERSION, bun and pnpm) and global packages"
if command -v vp >/dev/null; then skip "vp $(vp --version 2>/dev/null | grep -o 'vp v[0-9.]*' | head -1 | cut -d' ' -f2)"; else
  curl -fsSL https://vite.plus | CI=1 bash
fi
# shellcheck disable=SC1091
. "$HOME/.config/vite-plus/env"
vp env default "node@$NODE_VERSION"
installed=$(vp list -g 2>/dev/null || true)
missing=()
for p in "${VP_GLOBAL_PACKAGES[@]}"; do
  grep -qF "$p " <<<"$installed" || missing+=("$p")
done
if ((${#missing[@]})); then vp install -g "${missing[@]}"; else skip "all global packages"; fi

step "Rust"
if command -v rustup >/dev/null; then skip rustup; else
  # --no-modify-path: .zshrc already loads ~/.cargo/env.
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile default
fi

[[ $(uname -s) == Linux ]] && setup_linux_late

step "Rex terminal type"
# Gives Rex terminals TERM=xterm-rex, whose terminfo lets programs like Neovim
# restore the cursor on exit; the ssh guard sends xterm-256color to other hosts.
if command -v rex >/dev/null; then
  rex terminfo setup
  # System-wide too, so programs run through sudo find the entry.
  if [[ $(uname -s) == Linux ]]; then sudo "$(command -v rex)" terminfo setup --system; fi
  echo "    restart the Rex server (or log in again) for new terminals to pick it up"
else
  echo "    rex not installed yet; after installing it, run: rex terminfo setup"
  if [[ $(uname -s) == Linux ]]; then echo "    and: sudo \"\$(command -v rex)\" terminfo setup --system"; fi
fi

step "Neovim plugins and treesitter parsers"
# Plugins install from the lockfile on startup; the parsers are the ones init.lua lists.
nvim --headless -c 'lua
  local src = io.open(vim.fn.stdpath("config") .. "/init.lua"):read("*a")
  local langs = load("return " .. src:match("local treesitter_languages = (%b{})"))()
  require("nvim-treesitter").install(langs):wait(900000)' -c 'qa'
echo

step "Done"
if [[ -n $(yadm status --porcelain) ]]; then
  echo "    An installer changed tracked dotfiles; review with: yadm diff"
fi
echo "    Open a new terminal (or log in again) to start zsh with everything on PATH."
