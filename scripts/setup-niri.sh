#!/usr/bin/env bash
# niri + Dux Shell (DMS) user-side setup. Run after install-packages.sh and link.sh.
# The niri packages come from ppa:duxlabs/dux-repo (see packages/apt.txt).
#
# Dux Shell itself is NOT installed from apt: the PPA's "dms" package hard-depends on cava.
# Instead the UI lives in ~/.config/quickshell/dms and the `dms` CLI in ~/.local/bin/dms.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

DMS_VERSION="${DMS_VERSION:-v2.1.2}"
SHELL_REPO="https://github.com/duxlabs-dev/dux-shell.git"
QS_DIR="$HOME/.config/quickshell/dms"
# dms.service runs %h/.local/bin/dms, so that exact path is the one that counts
DMS_BIN="$HOME/.local/bin/dms"

step "Checking niri packages"
for bin in niri xwayland-satellite quickshell matugen; do
  has "$bin" && ok "$bin" || warn "$bin missing — run scripts/install-packages.sh"
done

step "Dux Shell UI ($DMS_VERSION) -> ${QS_DIR/#$HOME/\~}"
if [ -f "$QS_DIR/shell.qml" ]; then
  ok "already present ($(cat "$QS_DIR/VERSION" 2>/dev/null || echo unknown))"
else
  tmp="$(mktemp -d)"
  git clone -q --depth 1 --branch "$DMS_VERSION" "$SHELL_REPO" "$tmp/src"
  qml="$(find "$tmp/src" -maxdepth 3 -name shell.qml -print -quit)"
  [ -n "$qml" ] || die "shell.qml not found in $SHELL_REPO"
  ui_dir="$(dirname "$qml")"
  mkdir -p "$QS_DIR"
  cp -r "$ui_dir/." "$QS_DIR/"
  rm -rf "$tmp"
  ok "installed"
fi

step "dms CLI"
if [ -x "$DMS_BIN" ]; then
  ok "$("$DMS_BIN" version 2>/dev/null | head -1 || echo present)"
else
  warn "~/.local/bin/dms not found. Download the $DMS_VERSION 'dms' binary from the Dux releases"
  warn "(https://github.com/duxlabs-dev/dux-go/releases or https://duxlabs.dev/docs/dms),"
  warn "put it in ~/.local/bin/dms, chmod +x, and run this script again."
fi

if [ -x "$DMS_BIN" ] && [ -f "$HOME/.config/dms/plugins.lock.json" ]; then
  step "Restoring DMS plugins from plugins.lock.json"
  "$DMS_BIN" plugins restore "$HOME/.config/dms/plugins.lock.json" || warn "plugin restore failed — try: dms plugins restore"
fi

step "systemd user unit"
mkdir -p "$HOME/.config/systemd/user/niri.service.wants"
ln -sfn "$HOME/.config/systemd/user/dms.service" "$HOME/.config/systemd/user/niri.service.wants/dms.service"
systemctl --user daemon-reload
ok "dms.service starts with niri.service"

step "KDE Connect firewall ports (only if ufw is active)"
if has ufw && sudo -n true 2>/dev/null && sudo ufw status | grep -q 'Status: active'; then
  sudo ufw allow 1714:1764/udp >/dev/null && sudo ufw allow 1714:1764/tcp >/dev/null && ok "opened 1714-1764"
else
  info "skipped (ufw inactive or sudo needs a password). Manually: sudo ufw allow 1714:1764/{udp,tcp}"
fi

step "Screenshots folder"
mkdir -p "$HOME/Pictures/Screenshots" && ok "~/Pictures/Screenshots"

cat <<'EOF'

    Done. Log out, pick "Niri" in GDM's session menu and log in.
    Monitor names/modes in ~/.config/niri/config.kdl (output "HDMI-A-2" / "DP-1") are
    machine-specific: check yours with `niri msg outputs` and adjust.
EOF
