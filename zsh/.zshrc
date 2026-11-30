# ~/.zshrc — bash is the main shell; this keeps zsh usable with the same prompt.
export PATH="$HOME/.local/bin:$PATH:/usr/local/go/bin:$HOME/go/bin"
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
