# ~/.profile — executed by the command interpreter for login shells.
# Not read by bash if ~/.bash_profile or ~/.bash_login exists.

# if running bash, include .bashrc
if [ -n "$BASH_VERSION" ] && [ -f "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
fi

# user's private bin directories
[ -d "$HOME/bin" ] && PATH="$HOME/bin:$PATH"
[ -d "$HOME/.local/bin" ] && PATH="$HOME/.local/bin:$PATH"

# webi (envman) and Vite+, only if installed
[ -s "$HOME/.config/envman/load.sh" ] && . "$HOME/.config/envman/load.sh"
[ -f "$HOME/.vite-plus/env" ] && . "$HOME/.vite-plus/env"
