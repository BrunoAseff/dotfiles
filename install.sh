#!/usr/bin/env bash
# Bootstrap a fresh Ubuntu machine with these dotfiles.
#
#   ./install.sh              # everything (asks for sudo)
#   ./install.sh link         # only symlink configs
#   ./install.sh repos packages tools vscode gnome niri   # pick steps
#
# Steps run in the order below, whatever order they are given in.
set -euo pipefail
cd "$(dirname "$0")"
source scripts/lib.sh

ALL=(repos packages tools link vscode gnome niri)
declare -A DESC=(
  [repos]="third-party apt repos + keys        (sudo)"
  [packages]="apt + snap packages                 (sudo)"
  [tools]="nvm/node/pnpm, starship, go, lsd, lazydocker, Claude Code, Zed, Nerd Fonts"
  [link]="symlink configs into \$HOME (backs up existing files)"
  [vscode]="VS Code extensions"
  [gnome]="GNOME settings + extension settings (dconf)"
  [niri]="niri + Dux Shell user setup"
)

usage() {
  echo "usage: $0 [step…]"
  echo
  for s in "${ALL[@]}"; do printf '  %-9s %s\n' "$s" "${DESC[$s]}"; done
  exit 0
}

[[ "${1:-}" =~ ^(-h|--help)$ ]] && usage
selected=("$@")
[ ${#selected[@]} -eq 0 ] && selected=("${ALL[@]}")
for s in "${selected[@]}"; do [ -n "${DESC[$s]:-}" ] || die "unknown step: $s (see --help)"; done
want() { local s; for s in "${selected[@]}"; do [ "$s" = "$1" ] && return 0; done; return 1; }

grep -q '^ID=ubuntu' /etc/os-release 2>/dev/null || warn "not Ubuntu — apt steps may not work"

want repos    && bash scripts/setup-apt-repos.sh
want packages && bash scripts/install-packages.sh
want tools    && bash scripts/install-dev-tools.sh
want link     && bash scripts/link.sh
if want vscode; then
  if has code; then bash scripts/install-vscode-extensions.sh code
  else warn "VS Code not installed, skipped"; fi
fi
if want gnome; then
  if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] && has dconf; then bash scripts/gnome.sh load
  else warn "no GNOME session bus or dconf, skipped"; fi
fi
want niri     && bash scripts/setup-niri.sh

step "All done. See README.md → 'Manual steps' for what can't be automated."
