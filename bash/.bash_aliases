# ~/.bash_aliases — sourced by ~/.bashrc. Only aliases that degrade gracefully.

# lsd (installed by webi) — extra aliases only, plain `ls` is left alone
if command -v lsd >/dev/null 2>&1; then
    alias lla='lsd -lA'
    alias lt='lsd --tree --depth 2'
fi

# git
alias g='git'
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'
alias gco='git checkout'

# docker
alias d='docker'
alias dc='docker compose'
command -v lazydocker >/dev/null 2>&1 && alias lzd='lazydocker'

# misc
alias ..='cd ..'
alias ...='cd ../..'
alias reload='source ~/.bashrc'
alias dotfiles='cd ~/Repos/dotfiles'
