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
    failed=0
    for name in "${!PATHS[@]}"; do
      if dconf load "${PATHS[$name]}" <"$G/dconf/$name.conf"; then ok "$name"; else warn "$name failed"; failed=1; fi
    done
    # @HOME@ placeholder keeps the username out of the repo
    if sed "s#@HOME@#$HOME#g" "$G/extensions.conf" | dconf load /org/gnome/shell/extensions/; then
      ok "extension settings"
    else warn "extension settings failed"; failed=1; fi
    if gsettings set org.gnome.shell enabled-extensions "$(cat "$G/enabled-extensions.txt")"; then
      ok "enabled extensions"
    else warn "enabled extensions failed"; failed=1; fi
    [ $failed -eq 0 ] || die "some GNOME settings failed to load"
    ;;
  dump)
    step "Dumping GNOME settings into $G"
    failed=0
    # Run "$@" into a temp file; replace $dst only if the command succeeded.
    save() {
      local dst=$1 label=$2 tmp; shift 2
      tmp="$(mktemp)"
      if "$@" >"$tmp"; then mv "$tmp" "$dst" && ok "$label"
      else rm -f "$tmp"; warn "$label failed, kept the old file"; failed=1; fi
    }
    favorites() { local d; d="$(dconf dump /org/gnome/shell/)" || return 1; printf '[/]\n%s\n' "$(grep '^favorite-apps=' <<<"$d")"; }
    extensions() { local d; d="$(dconf dump /org/gnome/shell/extensions/)" || return 1; sed "s#$HOME/#@HOME@/#g" <<<"$d"; }
    for name in "${!PATHS[@]}"; do
      [ "$name" = shell ] && continue
      save "$G/dconf/$name.conf" "$name" dconf dump "${PATHS[$name]}"
    done
    save "$G/dconf/shell.conf" "shell (dock favorites)" favorites
    save "$G/extensions.conf" "extension settings" extensions
    save "$G/enabled-extensions.txt" "enabled extensions" gsettings get org.gnome.shell enabled-extensions
    [ $failed -eq 0 ] || die "some GNOME settings failed to dump"
    ;;
  *) die "usage: $0 load|dump" ;;
esac
