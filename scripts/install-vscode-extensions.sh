#!/usr/bin/env bash
# Install every VS Code extension listed in vscode/extensions.txt.
#   scripts/install-vscode-extensions.sh [code|cursor]
set -euo pipefail
source "$(dirname "$0")/lib.sh"

CLI="${1:-code}"
has "$CLI" || die "$CLI not found"

step "Installing extensions with $CLI"
installed="$("$CLI" --list-extensions)" || die "could not list installed extensions with $CLI"
installed="$(tr 'A-Z' 'a-z' <<<"$installed")"
failed=()
while read -r ext; do
  if grep -qx "$(tr 'A-Z' 'a-z' <<<"$ext")" <<<"$installed"; then
    ok "$ext"
  elif "$CLI" --install-extension "$ext" --force >/dev/null; then
    ok "$ext (installed)"
  else
    warn "$ext failed"
    failed+=("$ext")
  fi
done < <(read_list "$DOTFILES/vscode/extensions.txt")

[ ${#failed[@]} -eq 0 ] || die "${#failed[@]} extension(s) failed: ${failed[*]}"
