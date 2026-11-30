# ~/.bashrc — executed by bash(1) for interactive non-login shells.
# Managed by ~/Repos/dotfiles (linked by scripts/link.sh). Machine-only tweaks go in
# ~/.bashrc.local, which is sourced at the end and never committed.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# ── History ──────────────────────────────────────────────────────────────────
HISTCONTROL=ignoreboth      # no duplicates, no lines starting with a space
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s histappend
shopt -s checkwinsize

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# ── Colors & aliases ─────────────────────────────────────────────────────────
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:  sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'


# ── Completion ───────────────────────────────────────────────────────────────
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# ── PATH helpers ─────────────────────────────────────────────────────────────
path_prepend() { [ -d "$1" ] && case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac; }
path_append()  { [ -d "$1" ] && case ":$PATH:" in *":$1:"*) ;; *) PATH="$PATH:$1" ;; esac; }

path_prepend "$HOME/.local/bin"
path_append  "/usr/local/go/bin"
path_append  "$HOME/.local/opt/go/bin"   # Go installed by webi
path_append  "$HOME/go/bin"              # go install …
path_prepend "$HOME/.stripe/bin"         # Stripe CLI

# ── Node (nvm + pnpm) ────────────────────────────────────────────────────────
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

export PNPM_HOME="$HOME/.local/share/pnpm"
path_prepend "$PNPM_HOME"

# ── Tool environments (each one only if installed) ───────────────────────────
[ -s "$HOME/.config/envman/load.sh" ] && . "$HOME/.config/envman/load.sh"   # webi
[ -f "$HOME/.vite-plus/env" ]         && . "$HOME/.vite-plus/env"           # Vite+
[ -f "$HOME/.railway/env" ]           && . "$HOME/.railway/env"             # Railway CLI
[ -f "$HOME/.android-dev-env" ]       && . "$HOME/.android-dev-env"         # Android SDK / JBR
[ -f "$HOME/emsdk/emsdk_env.sh" ]     && EMSDK_QUIET=1 . "$HOME/emsdk/emsdk_env.sh" >/dev/null

export PATH
unset -f path_prepend path_append

# Aliases come after PATH so their `command -v` guards can see tools in ~/.local/bin
[ -f ~/.bash_aliases ] && . ~/.bash_aliases

# ── Prompt ───────────────────────────────────────────────────────────────────
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
fi

# ── Local overrides (not tracked) ────────────────────────────────────────────
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
