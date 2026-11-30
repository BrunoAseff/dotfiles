#!/usr/bin/env bash
# Add the third-party apt repositories (and their signing keys) used by packages/apt.txt.
# The .sources definitions live in packages/apt-sources/. Needs sudo.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
need_sudo

CODENAME="$(. /etc/os-release && echo "$VERSION_CODENAME")"

# sources file -> keyring path | key URL (empty URL = the vendor .deb installs its own key)
declare -A KEYS=(
  [1password]="/usr/share/keyrings/1password-archive-keyring.gpg|https://downloads.1password.com/linux/keys/1password.asc"
  [docker]="/etc/apt/keyrings/docker.gpg|https://download.docker.com/linux/ubuntu/gpg"
  [google-chrome]="/usr/share/keyrings/google-chrome.gpg|https://dl.google.com/linux/linux_signing_key.pub"
  [vscode]="/usr/share/keyrings/microsoft.gpg|https://packages.microsoft.com/keys/microsoft.asc"
  [steam-stable]="/usr/share/keyrings/steam.gpg|https://repo.steampowered.com/steam/archive/stable/steam.gpg"
  [cursor]="/usr/share/keyrings/anysphere.gpg|https://downloads.cursor.com/keys/anysphere.asc"
  [claude-desktop]="/usr/share/keyrings/claude-desktop-archive-keyring.asc|"
  [chatgpt]="/usr/share/keyrings/chatgpt-archive-keyring.gpg|"
)

step "Base tools"
$SUDO apt-get update -qq
$SUDO apt-get install -y -qq ca-certificates curl gnupg software-properties-common >/dev/null
$SUDO install -d -m 0755 /etc/apt/keyrings

step "Signing keys + .sources files"
for src in "$DOTFILES"/packages/apt-sources/*.sources; do
  name="$(basename "$src" .sources)"
  IFS='|' read -r keyring url <<<"${KEYS[$name]:-|}"
  if [ -n "$keyring" ] && [ ! -s "$keyring" ]; then
    if [ -z "$url" ]; then
      warn "$name: no public key URL known — install the vendor .deb once (it adds its own repo + key). Skipped."
      continue
    fi
    tmp="$(mktemp)"
    curl -fsSL "$url" -o "$tmp"
    if [[ "$keyring" == *.asc ]] || ! grep -q -- '-----BEGIN PGP' "$tmp"; then
      $SUDO install -m 0644 "$tmp" "$keyring"
    else
      gpg --dearmor <"$tmp" | $SUDO tee "$keyring" >/dev/null
      $SUDO chmod 0644 "$keyring"
    fi
    rm -f "$tmp"
    ok "key for $name"
  fi
  # docker publishes per-release suites; follow the running release
  sed "s/^Suites: resolute$/Suites: $CODENAME/" "$src" | $SUDO tee "/etc/apt/sources.list.d/$name.sources" >/dev/null
  ok "$name.sources"
done

step "PPAs"
$SUDO add-apt-repository -y -n ppa:duxlabs/dux-repo      # niri, quickshell, matugen, dux-gop, xwayland-satellite
$SUDO add-apt-repository -y -n ppa:obsproject/obs-studio

step "apt update"
$SUDO dpkg --add-architecture i386   # Steam
$SUDO apt-get update
