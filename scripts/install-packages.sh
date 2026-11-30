#!/usr/bin/env bash
# Install apt packages from packages/apt.txt and snaps from packages/snap.txt. Needs sudo.
# Packages that are not available (e.g. a repo was skipped) are reported, not fatal.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need_sudo

step "apt packages"
mapfile -t wanted < <(read_list "$DOTFILES/packages/apt.txt")
available=()
missing=()
for p in "${wanted[@]}"; do
  if apt-cache show "$p" >/dev/null 2>&1; then available+=("$p"); else missing+=("$p"); fi
done
# --no-install-recommends keeps niri/DMS from dragging alacritty, fuzzel, cava, etc.
$SUDO apt-get install -y --no-install-recommends "${available[@]}"
[ ${#missing[@]} -eq 0 ] || warn "not found in apt (repo missing?): ${missing[*]}"

if getent group docker >/dev/null; then
  step "docker group"
  user="${SUDO_USER:-$USER}"
  if id -nG "$user" | grep -qw docker; then
    ok "$user is already in the docker group"
  else
    $SUDO usermod -aG docker "$user" && ok "added $user to docker (log out and back in)"
  fi
fi

if has snap; then
  step "snaps"
  while read -r s; do $SUDO snap install "$s" || warn "snap $s failed"; done < <(read_list "$DOTFILES/packages/snap.txt")
fi
