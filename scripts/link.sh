#!/usr/bin/env bash
# Symlink the configs in this repo into $HOME.
# Existing files that are not already our symlinks are moved to ~/.dotfiles-backup/<timestamp>/.
#
#   scripts/link.sh            # link everything
#   scripts/link.sh --dry-run  # only show what would happen
set -euo pipefail
source "$(dirname "$0")/lib.sh"

DRY=0
[ "${1:-}" = "--dry-run" ] && DRY=1
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo path  ->  target path
LINKS=(
  "bash/.bashrc                 $HOME/.bashrc"
  "bash/.bash_aliases           $HOME/.bash_aliases"
  "bash/.profile                $HOME/.profile"
  "zsh/.zshrc                   $HOME/.zshrc"
  "git/.gitconfig               $HOME/.gitconfig"
  "git/ignore                   $HOME/.config/git/ignore"
  "starship/starship.toml       $HOME/.config/starship.toml"
  "ghostty/config               $HOME/.config/ghostty/config"
  "ghostty/niri.conf            $HOME/.config/ghostty/niri.conf"
  "ghostty/themes/synthwave     $HOME/.config/ghostty/themes/synthwave"
  "niri/config.kdl              $HOME/.config/niri/config.kdl"
  "systemd/user/dms.service     $HOME/.config/systemd/user/dms.service"
  "autostart/com.onepassword.OnePassword.desktop   $HOME/.config/autostart/com.onepassword.OnePassword.desktop"
  "autostart/org.kde.kdeconnect.daemon.desktop     $HOME/.config/autostart/org.kde.kdeconnect.daemon.desktop"
  "vscode/settings.json         $HOME/.config/Code/User/settings.json"
  "zed/settings.json            $HOME/.config/zed/settings.json"
  "nvim                         $HOME/.config/nvim"
  "claude/settings.json         $HOME/.claude/settings.json"
)

# Dux Shell rewrites its settings at runtime (atomic replace breaks symlinks), so
# these are COPIED once instead of linked. Use scripts/dump.sh to bring changes back.
COPIES=(
  "dms/settings.json            $HOME/.config/dms/settings.json"
  "dms/clsettings.json          $HOME/.config/dms/clsettings.json"
  "dms/plugin_settings.json     $HOME/.config/dms/plugin_settings.json"
  "dms/plugins.lock.json        $HOME/.config/dms/plugins.lock.json"
  "codex/config.toml            $HOME/.codex/config.toml"
)

run() { if [ $DRY -eq 1 ]; then info "[dry-run] $*"; else "$@"; fi; }

backup_if_needed() {
  local dst=$1
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    run mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
    run mv "$dst" "$BACKUP/${dst#$HOME/}"
    warn "backed up $dst"
  fi
}

step "Linking dotfiles into $HOME"
for entry in "${LINKS[@]}"; do
  read -r src dst <<<"$entry"
  src="$DOTFILES/$src"
  [ -e "$src" ] || { warn "missing $src, skipped"; continue; }
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    ok "${dst/#$HOME/\~} (already linked)"
    continue
  fi
  backup_if_needed "$dst"
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$src" "$dst"
  ok "${dst/#$HOME/\~} -> ${src#$DOTFILES/}"
done

step "Copying files that apps rewrite themselves (only if missing)"
for entry in "${COPIES[@]}"; do
  read -r src dst <<<"$entry"
  src="$DOTFILES/$src"
  if [ -e "$dst" ]; then
    info "${dst/#$HOME/\~} exists, left alone"
    continue
  fi
  run mkdir -p "$(dirname "$dst")"
  run cp "$src" "$dst"
  ok "${dst/#$HOME/\~} (copied)"
done

# Dux Shell starts only with niri: link it into niri.service.wants (no [Install] section on purpose)
if [ -e "$HOME/.config/systemd/user/dms.service" ]; then
  run mkdir -p "$HOME/.config/systemd/user/niri.service.wants"
  run ln -sfn "$HOME/.config/systemd/user/dms.service" "$HOME/.config/systemd/user/niri.service.wants/dms.service"
  has systemctl && run systemctl --user daemon-reload || true
fi

[ -f "$HOME/.gitconfig.local" ] || warn "create ~/.gitconfig.local with your git email (see git/gitconfig.local.example)"
[ -d "$BACKUP" ] && info "Backups saved in $BACKUP"
exit 0
