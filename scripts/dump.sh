#!/usr/bin/env bash
# Pull the current machine's state back into the repo (the reverse of install.sh).
# Symlinked files are already live; this refreshes everything that is copied or generated.
# Review with `git diff` before committing — nothing sensitive should go in.
set -euo pipefail
source "$(dirname "$0")/lib.sh"
cd "$DOTFILES"

step "Dux Shell settings"
if [ -d "$HOME/.config/dms" ]; then
  cp "$HOME/.config/dms/settings.json" "$HOME/.config/dms/clsettings.json" "$HOME/.config/dms/plugins.lock.json" dms/
  # plugin_settings.json without the paired KDE Connect device id
  python3 - "$HOME/.config/dms/plugin_settings.json" dms/plugin_settings.json <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
d.get("dankKDEConnect", {}).pop("selectedDeviceId", None)
with open(sys.argv[2], "w") as f:
    json.dump(d, f, indent=2); f.write("\n")
PY
  ok "dms/"
fi

step "Codex (portable sections only)"
if [ -f "$HOME/.codex/config.toml" ]; then
  python3 - "$HOME/.codex/config.toml" codex/config.toml <<'PY'
import sys
keep = ("[desktop]", "[desktop.appearance", "[features]")
out, on = [], True
for line in open(sys.argv[1]).read().splitlines():
    if line.startswith("["):
        on = line.startswith(keep)
    if on:
        out.append(line)
hdr = ("# Codex settings — only portable preferences are kept here.\n"
       "# Trusted project paths, MCP servers, plugin state and other machine-specific\n"
       "# sections are intentionally left out.\n")
open(sys.argv[2], "w").write(hdr + "\n".join(out).rstrip() + "\n")
PY
  ok "codex/config.toml"
fi

step "VS Code extensions"
has code && code --list-extensions >vscode/extensions.txt && ok "vscode/extensions.txt"

step "GNOME"
has dconf && "$DOTFILES/scripts/gnome.sh" dump

step "Manually installed apt packages not yet in packages/apt.txt"
if has apt-mark; then
  comm -23 <(apt-mark showmanual | LC_ALL=C sort) <(read_list packages/apt.txt | LC_ALL=C sort) \
    | grep -vE '^(linux-|grub|shim|lib|language-pack|ubuntu-|efibootmgr|init$|dash$|bsdutils|diffutils|findutils|grep$|gzip$|hostname$|ncurses|lsb-release|wpasupplicant|gcc$|fuse$|ibus-|m17n|netdata)' \
    | sed 's/^/    /' || true
fi

step "Done — review with: git -C $DOTFILES diff"
