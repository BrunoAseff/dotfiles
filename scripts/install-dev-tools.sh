#!/usr/bin/env bash
# User-level dev tools (no sudo, except starship which installs to /usr/local/bin).
# Each tool is skipped if it is already installed.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

NODE_VERSION="${NODE_VERSION:-20}"   # nvm default alias on the current machine
NVM_VERSION="${NVM_VERSION:-v0.40.3}"

step "nvm + Node $NODE_VERSION + pnpm"
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | PROFILE=/dev/null bash
fi
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"
nvm install "$NODE_VERSION" >/dev/null || die "nvm install $NODE_VERSION failed"
nvm alias default "$NODE_VERSION" >/dev/null
ok "node $(node -v)"
has pnpm || npm install -g pnpm >/dev/null
ok "pnpm $(pnpm -v)"

step "Starship prompt"
if has starship; then ok "already installed"; else curl -fsSL https://starship.rs/install.sh | sh -s -- -y; fi

step "webi: Go + lsd"
if [ ! -x "$HOME/.local/bin/webi" ]; then curl -fsSL https://webi.sh/webi | sh; fi
export PATH="$HOME/.local/bin:$PATH"
has go  || [ -x "$HOME/.local/opt/go/bin/go" ] || webi go
has lsd || webi lsd
ok "go + lsd"

step "gopls (used by Claude Code's gopls-lsp plugin)"
export PATH="$PATH:$HOME/.local/opt/go/bin:/usr/local/go/bin:$HOME/go/bin"
if has gopls; then ok "already installed"
elif has go; then go install golang.org/x/tools/gopls@latest && ok "gopls -> ~/go/bin"
else warn "go not on PATH, gopls skipped"; fi

step "LazyVim helpers: lazygit + tree-sitter CLI"
if has lazygit; then ok "lazygit already installed"
elif has go; then go install github.com/jesseduffield/lazygit@latest && ok "lazygit -> ~/go/bin"
else warn "go not on PATH, lazygit skipped"; fi
if has tree-sitter; then ok "tree-sitter already installed"
else npm install -g tree-sitter-cli >/dev/null && ok "tree-sitter-cli"; fi

step "lazydocker"
if has lazydocker; then ok "already installed"; else
  curl -fsSL https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | DIR="$HOME/.local/bin" bash
fi

step "Claude Code"
if has claude; then ok "already installed"; else curl -fsSL https://claude.ai/install.sh | bash; fi

step "Zed"
if has zed; then ok "already installed"; else curl -fsSL https://zed.dev/install.sh | sh; fi

step "Nerd Fonts (0xProto, JetBrainsMono)"
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
for font in 0xProto JetBrainsMono; do
  if fc-list | grep -qi "${font} Nerd Font"; then ok "$font already installed"; continue; fi
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${font}.tar.xz" -o "$tmp/f.tar.xz"
  mkdir -p "$FONT_DIR/$font" && tar -xJf "$tmp/f.tar.xz" -C "$FONT_DIR/$font"
  rm -rf "$tmp"
  ok "$font"
done
fc-cache -f >/dev/null

cat <<'EOF'

    Not automated (install by hand when needed — see README "Manual steps"):
      Railway CLI, Stripe CLI, Vite+, Codex, emsdk, Android Studio + SDK,
      AppImages (Obsidian, HTTPie, Helium, LDtk), Aseprite, AppImageLauncher.
EOF
