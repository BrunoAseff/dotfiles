#!/usr/bin/env bash
# Shared helpers for the dotfiles scripts. Source it, don't run it.

DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export DOTFILES

if [ -t 1 ]; then
  _c_blue=$'\e[1;34m'; _c_yellow=$'\e[1;33m'; _c_red=$'\e[1;31m'; _c_green=$'\e[1;32m'; _c_off=$'\e[0m'
else
  _c_blue=; _c_yellow=; _c_red=; _c_green=; _c_off=
fi

step() { printf '\n%s==>%s %s\n' "$_c_blue" "$_c_off" "$*"; }
info() { printf '    %s\n' "$*"; }
ok()   { printf '    %s✓%s %s\n' "$_c_green" "$_c_off" "$*"; }
warn() { printf '    %s!%s %s\n' "$_c_yellow" "$_c_off" "$*" >&2; }
die()  { printf '%sx%s %s\n' "$_c_red" "$_c_off" "$*" >&2; exit 1; }

has() { command -v "$1" >/dev/null 2>&1; }

# Read a package list: strips comments and blank lines.
read_list() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"; }

need_sudo() {
  if [ "$(id -u)" -ne 0 ]; then
    has sudo || die "sudo is required"
    sudo -v || die "could not get sudo"
    SUDO=sudo
  else
    SUDO=
  fi
}
