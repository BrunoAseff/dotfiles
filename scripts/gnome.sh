#!/usr/bin/env bash
# Load or dump the GNOME settings kept in gnome/.
#   scripts/gnome.sh load   # apply repo -> dconf
#   scripts/gnome.sh dump   # save dconf -> repo
# Extensions themselves must be installed first (Extension Manager or extensions.gnome.org):
# see gnome/enabled-extensions.txt for the list.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
has dconf || die "dconf not found (is this a GNOME system?)"

G="$DOTFILES/gnome"
# file in gnome/dconf -> dconf path
declare -A PATHS=(
  [interface]=/org/gnome/desktop/interface/
  [wm-keybindings]=/org/gnome/desktop/wm/keybindings/
  [mutter]=/org/gnome/mutter/
  [input-sources]=/org/gnome/desktop/input-sources/
  [peripherals]=/org/gnome/desktop/peripherals/
  [shell]=/org/gnome/shell/
)

case "${1:-}" in
  load)
    step "Loading GNOME settings"
    for name in "${!PATHS[@]}"; do
      dconf load "${PATHS[$name]}" <"$G/dconf/$name.conf" && ok "$name"
    done
    # @HOME@ placeholder keeps the username out of the repo
    sed "s#@HOME@#$HOME#g" "$G/extensions.conf" | dconf load /org/gnome/shell/extensions/ && ok "extension settings"
    gsettings set org.gnome.shell enabled-extensions "$(cat "$G/enabled-extensions.txt")" && ok "enabled extensions"
    ;;
  dump)
    step "Dumping GNOME settings into $G"
    for name in "${!PATHS[@]}"; do
      [ "$name" = shell ] && continue
      dconf dump "${PATHS[$name]}" >"$G/dconf/$name.conf" && ok "$name"
    done
    printf '[/]\n%s\n' "$(dconf dump /org/gnome/shell/ | grep '^favorite-apps=')" >"$G/dconf/shell.conf" && ok "shell (dock favorites)"
    dconf dump /org/gnome/shell/extensions/ | sed "s#$HOME/#@HOME@/#g" >"$G/extensions.conf" && ok "extension settings"
    gsettings get org.gnome.shell enabled-extensions >"$G/enabled-extensions.txt" && ok "enabled extensions"
    ;;
  *) die "usage: $0 load|dump" ;;
esac
