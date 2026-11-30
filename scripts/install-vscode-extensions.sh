#!/usr/bin/env bash
# Install every VS Code extension listed in vscode/extensions.txt.
#   scripts/install-vscode-extensions.sh [code|cursor]
set -euo pipefail
source "$(dirname "$0")/lib.sh"

CLI="${1:-code}"
has "$CLI" || die "$CLI not found"

step "Installing extensions with $CLI"
installed="$("$CLI" --list-extensions 2>/dev/null | tr 'A-Z' 'a-z')"
while read -r ext; do
  if grep -qx "$(tr 'A-Z' 'a-z' <<<"$ext")" <<<"$installed"; then
    ok "$ext"
  else
    "$CLI" --install-extension "$ext" --force >/dev/null && ok "$ext (installed)" || warn "$ext failed"
  fi
done < <(read_list "$DOTFILES/vscode/extensions.txt")
