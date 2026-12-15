# dotfiles

My Linux desktop setup: **Ubuntu 26.04** with two sessions side by side —
**GNOME** (default, with extensions) and **niri** + **Dux Shell (DMS)** — plus the terminal,
editors and dev tools I use every day.

Everything here is safe to publish: no tokens, keys, emails or device IDs. Identity and
machine-only settings go in untracked `*.local` files.

## Quick start (new machine)

```bash
sudo apt install -y git
git clone https://github.com/BrunoAseff/dotfiles.git ~/Repos/dotfiles
cd ~/Repos/dotfiles
./install.sh            # everything; or pick steps, e.g. ./install.sh link tools
```

| Step       | What it does                                                                  | Script |
| ---------- | ----------------------------------------------------------------------------- | ------ |
| `repos`    | Third-party apt repos + signing keys, Dux and OBS PPAs (sudo)                 | `scripts/setup-apt-repos.sh` |
| `packages` | apt packages from `packages/apt.txt`, snaps from `packages/snap.txt` (sudo)   | `scripts/install-packages.sh` |
| `tools`    | nvm + Node + pnpm, Starship, Go + lsd (webi), lazygit + tree-sitter CLI, lazydocker, Claude Code, Zed, Nerd Fonts | `scripts/install-dev-tools.sh` |
| `link`     | Symlinks configs into `$HOME`; existing files go to `~/.dotfiles-backup/<date>/` | `scripts/link.sh` |
| `vscode`   | Installs the extensions in `vscode/extensions.txt`                            | `scripts/install-vscode-extensions.sh` |
| `gnome`    | Loads GNOME + extension settings with `dconf`                                 | `scripts/gnome.sh load` |
| `niri`     | Dux Shell UI, plugins, systemd unit, KDE Connect ports                        | `scripts/setup-niri.sh` |

Every script is idempotent: re-running skips what is already in place.
Preview the links first with `scripts/link.sh --dry-run`.

### After installing

```bash
cp git/gitconfig.local.example ~/.gitconfig.local   # then set your email
```

```bash
gh auth login
```

Then log out and back in (docker group, fonts, shell), and pick **Ubuntu** or **Niri** in GDM.

## Keeping the repo up to date

Most configs are **symlinks**, so editing them on the machine edits the repo directly.
A few files are rewritten by their apps (Dux Shell settings, Codex) or live in dconf, so they are
copied instead. To pull the current machine's state back in:

```bash
scripts/dump.sh       # refresh copied files, GNOME dconf, VS Code extensions
git diff              # review — nothing sensitive should show up
```

`dump.sh` also lists manually installed apt packages that are not in `packages/apt.txt` yet.

## What's inside

```
.
├── install.sh                  bootstrap entry point
├── scripts/                    install / link / dump helpers (see table above)
├── packages/
│   ├── apt.txt                 apt packages, grouped and commented
│   ├── snap.txt                extra snaps
│   └── apt-sources/            deb822 .sources for 1Password, Chrome, VS Code, Cursor,
│                               Docker, Steam, Claude, ChatGPT
├── bash/                       .bashrc, .bash_aliases, .profile
├── zsh/                        .zshrc (Starship only — bash is the main shell)
├── git/                        .gitconfig (gh credential helper), global ignore, local example
├── starship/
│   ├── starship.toml           current prompt (minimal, Nerd Font icons)
│   └── themes/                 pastel-powerline.toml — the previous powerline prompt
├── ghostty/
│   ├── config                  GNOME look: IR Black, 60% opacity, bar cursor
│   ├── niri.conf               niri-only overlay: wallpaper colors (dankcolors theme)
│   └── themes/synthwave
├── niri/config.kdl             niri compositor: input, monitors, layout, rules, keybinds
├── dms/                        Dux Shell: bar/dock/lockscreen settings, plugins lockfile
├── systemd/user/dms.service    starts Dux Shell only inside niri
├── autostart/                  1Password (silent), KDE Connect (niri only)
├── gnome/
│   ├── enabled-extensions.txt
│   ├── extensions.conf         dconf dump of all extension settings
│   └── dconf/                  interface, keybindings, mutter, input, peripherals, dock
├── vscode/                     settings.json + extensions.txt
├── zed/settings.json
├── nvim/                       LazyVim config (whole folder linked to ~/.config/nvim)
├── claude/settings.json        Claude Code
└── codex/config.toml           Codex (portable sections only)
```

### Linked vs copied

| Linked (live, edits go to the repo)                     | Copied once (refresh with `dump.sh`)          |
| ------------------------------------------------------- | --------------------------------------------- |
| bash, zsh, git, starship, ghostty, niri, dms.service, autostart, VS Code, Zed, Neovim, Claude Code | `~/.config/dms/*.json`, `~/.codex/config.toml`, GNOME dconf |

## Desktop

### GNOME session

- Dark style, **green** accent, Papirus icons, Ubuntu Sans, animations off.
- Keyboard layout `br`; `Ctrl+1…4` switch workspaces; dynamic workspaces on the primary display.
- Extensions: Ubuntu Dock (autohide, bottom), Tiling Assistant, Vitals, Blur my Shell,
  Just Perfection, User Themes, System Monitor, Desktop Icons (DING), Search Light,
  Customize Clock on Lock Screen.
  Install them with *Extension Manager* (`gnome-shell-extension-manager`), then `scripts/gnome.sh load`.
- Dock favorites: Ghostty, Chrome, VS Code, Obsidian, Files.

### niri + Dux Shell session

niri runs as a **second session**: nothing in it affects GNOME. Dux Shell (DMS) provides the
bar, dock, launcher, notifications, lock screen and wallpaper-based theming (matugen).

- `dms` CLI lives in `~/.local/bin/dms`, the UI in `~/.config/quickshell/dms` (installed by
  `scripts/setup-niri.sh`, pinned to `v2.1.2`). The PPA's `dms` package is skipped because it
  hard-depends on `cava`.
- Plugins (restored from `dms/plugins.lock.json`): **DankKDEConnect**, **Quick Capture**
  (screenshot editor / recorder), **Wallpaper Carousel**.
- Files Dux generates at runtime are **not** tracked: `~/.config/niri/dms/*.kdl`,
  `ghostty/themes/dankcolors`, `gtk-*/dank-colors.css`, `zed/themes/dank-zed-theme.json`.
  niri includes them with `optional=true`, so it starts fine before Dux has run.
- Monitors are machine-specific (`HDMI-A-2` 1080p on the left, `DP-1` 2560×1080 ultrawide on the
  right). Run `niri msg outputs` on a new machine and adjust `niri/config.kdl`.

#### niri keybindings

`Mod` = Super.

| Keys | Action |
| --- | --- |
| `Mod+Space` / `Mod+D` / `Mod+S` / `Mod+N` | Launcher / Dashboard / Control center / Notifications |
| `Mod+Comma` | Dux settings |
| `Mod+Escape`, `Mod+Shift+E` | Power menu |
| `Mod+Alt+L` | Lock screen |
| `Mod+Y` | Wallpaper carousel |
| `Ctrl+Alt+Delete` | Task manager |
| `Mod+Return`, `Mod+T` | Ghostty (with `niri.conf` colors) |
| `Mod+H/J/K/L` or arrows | Focus left / down / up / right |
| `Mod+Shift+H/J/K/L` | Move column / window |
| `Mod+Ctrl+H/L`, `Mod+Shift+Ctrl+H/L` | Focus monitor / move column to monitor |
| `Ctrl+1…9`, `Ctrl+Shift+1…9` | Go to workspace / move column there |
| `Mod+U` / `Mod+I`, `Mod+Tab` | Workspace down / up, previous workspace |
| `Mod+R`, `Mod+Shift+R` | Cycle preset column widths (⅓, ½, ⅔, full) |
| `Mod+Minus/Equal` (+`Shift` for height) | Resize ±10% |
| `Mod+F`, `Mod+Shift+F`, `Mod+M` | Maximize column, fullscreen, maximize to edges |
| `Mod+C`, `Mod+W` | Center column, tabbed column |
| `Mod+[` / `Mod+]` | Consume / expel window |
| `Mod+Shift+Space`, `Mod+Ctrl+Space` | Toggle floating, swap focus floating ↔ tiling |
| `Mod+Q`, `Mod+O` | Close window, overview |
| `Alt+Tab`, `Alt+grave` | Recent windows (all / same app) |
| `Print`, `Ctrl+Print`, `Alt+Print` | Quick Capture: full / region / window + editor |
| `Mod+Alt+R` | Toggle screen recording |
| `Shift+Print` | niri's plain screenshot |
| `Mod+Shift+Slash` | Keybind cheatsheet |
| `Mod+Shift+P` | Monitors off |
| `Mod+Shift+Ctrl+E` | Quit niri |

## Terminal & shell

- **Ghostty** as the terminal, **bash** as the shell, **Starship** prompt.
- `.bashrc` only sources tool environments that exist (nvm, pnpm, webi, Vite+, Railway, Android,
  emsdk, Stripe), so it works on a fresh machine before everything is installed.
- Machine-only additions go in `~/.bashrc.local` / `~/.zshrc.local` (git-ignored).
- Fonts: **0xProto Nerd Font** and **JetBrainsMono Nerd Font** (Zed terminal).

## Editors

- **VS Code**: Prettier on save, Flow icons (`flow-dim`), Ayu Dark, JetBrains Mono, compact menu bar,
  AI features off.
  `scripts/install-vscode-extensions.sh cursor` installs the same list into Cursor.
- **Zed**: VS Code keymap, Ayu Dark, AI agent off, same file associations as VS Code.
- **Neovim**: [LazyVim](https://www.lazyvim.org/) starter. Extras are listed in `nvim/lazyvim.json`
  (TypeScript, ESLint, Prettier, Tailwind, Python, Go, Rust, Kotlin, Docker, JSON, YAML, TOML,
  Markdown); own tweaks in `nvim/lua/config/` and `nvim/lua/plugins/`. Plugin versions are pinned
  in `nvim/lazy-lock.json`. The first `nvim` start installs the plugins, Mason tools and Treesitter
  parsers. Needs `ripgrep`, `fd-find`, `fzf`, `wl-clipboard` (apt) and `lazygit`, `tree-sitter` (`tools` step).

## Manual steps

Things that need a login, a license or a GUI, so they are not automated:

- **1Password**: sign in, then enable the SSH agent / CLI integration if needed.
- **GitHub**: `gh auth login`; add SSH keys (`~/.ssh` is never stored here).
- **Dux Shell `dms` binary**: if `scripts/setup-niri.sh` says it's missing, download it
  from the Dux releases into `~/.local/bin/dms`.
- **KDE Connect**: pair the phone again (the device ID is not stored).
- **Weather / wallpaper** in Dux: pick location and wallpaper in Dux settings (`Mod+Comma`).
- **AppImages** in `~/Applications` (integrated by AppImageLauncher): Obsidian, HTTPie,
  Helium browser, LDtk. AppImageLauncher and Aseprite were installed from `.deb` files.
- **CLIs with their own installers**: Railway, Stripe, Vite+, Codex, Emscripten (`~/emsdk`).
- **Android**: Android Studio in `~/android-studio`, SDK in `~/Android/Sdk`. Create
  `~/.android-dev-env` with `ANDROID_HOME`, `JAVA_HOME` (Studio's `jbr`) and the SDK `PATH`s;
  `.bashrc` sources it.
- **Steam**: `steam-launcher` from apt (i386 architecture is enabled by `setup-apt-repos.sh`).
- **Claude Desktop / ChatGPT**: if `setup-apt-repos.sh` skipped their repos, install the vendor
  `.deb` once and it adds its own apt repo.
