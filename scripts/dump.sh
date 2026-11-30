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
# Parse the TOML (header indentation doesn't matter) and keep only portable settings:
# top-level scalars, [desktop] minus per-path preferences, and [features].
import json, sys, tomllib
data = tomllib.load(open(sys.argv[1], "rb"))
DROP_DESKTOP = {"open-in-target-preferences"}

def val(v):
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return repr(v)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list): return "[" + ", ".join(val(x) for x in v) + "]"
    raise TypeError(type(v))

def key(k):
    return k if k.replace("-", "").replace("_", "").isalnum() else json.dumps(k)

def table(path, t, out):
    out.append("\n[" + ".".join(key(p) for p in path) + "]")
    out.extend(f"{key(k)} = {val(v)}" for k, v in t.items() if not isinstance(v, dict))
    for k, v in t.items():
        if isinstance(v, dict): table(path + [k], v, out)

out = [f"{key(k)} = {val(v)}" for k, v in data.items() if not isinstance(v, dict)]
desktop = {k: v for k, v in data.get("desktop", {}).items() if k not in DROP_DESKTOP}
if desktop: table(["desktop"], desktop, out)
if "features" in data: table(["features"], data["features"], out)
hdr = ("# Codex settings — only portable preferences are kept here.\n"
       "# Trusted project paths, MCP servers, plugin state and other machine-specific\n"
       "# sections are intentionally left out.\n")
open(sys.argv[2], "w").write(hdr + "\n".join(out).strip() + "\n")
PY
  ok "codex/config.toml"
fi

step "VS Code extensions"
if has code; then
  tmp="$(mktemp)"
  if code --list-extensions >"$tmp"; then mv "$tmp" vscode/extensions.txt && ok "vscode/extensions.txt"
  else rm -f "$tmp"; warn "code --list-extensions failed, kept vscode/extensions.txt"; fi
fi

step "GNOME"
has dconf && "$DOTFILES/scripts/gnome.sh" dump

step "Manually installed apt packages not yet in packages/apt.txt"
if has apt-mark; then
  comm -23 <(apt-mark showmanual | LC_ALL=C sort) <(read_list packages/apt.txt | LC_ALL=C sort) \
    | grep -vE '^(linux-|grub|shim|lib|language-pack|ubuntu-|efibootmgr|init$|dash$|bsdutils|diffutils|findutils|grep$|gzip$|hostname$|ncurses|lsb-release|wpasupplicant|gcc$|fuse$|ibus-|m17n|netdata)' \
    | sed 's/^/    /' || true
fi

step "Done — review with: git -C $DOTFILES diff"
