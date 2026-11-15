# --- ENVIRONMENT ---
export ZSH="$HOME/.oh-my-zsh"
export EDITOR='nvim'
export VISUAL='nvim'
# Ghostty sets TERM=xterm-ghostty itself outside tmux; don't override inside tmux
if [[ -z "$TMUX" ]]; then
  export TERM="xterm-ghostty"
fi
export LANG="en_US.UTF-8"

# --- PATH (Deduplicated) ---
typeset -U path
path=(
  "$HOME/bin"
  "$HOME/.local/bin"
  "$HOME/.npm-global/bin"
  "$HOME/.cargo/bin"
  "/usr/local/bin"
  $path
)
export PATH

# ---  OH MY ZSH SETUP ---
ZSH_THEME="robbyrussell"

# Ensure autosuggestions & syntax-highlighting are cloned to $ZSH_CUSTOM/plugins
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

if [[ -f $ZSH/oh-my-zsh.sh ]]; then
  source $ZSH/oh-my-zsh.sh
else
  print -u2 "oh-my-zsh not found at $ZSH/oh-my-zsh.sh — skipping"
fi

 # --- HISTORY SETTINGS ---
HISTSIZE=100000
SAVEHIST=100000
HISTFILE=~/.zsh_history

# Core history sharing options
setopt SHARE_HISTORY              # Share history across all sessions
setopt INC_APPEND_HISTORY         # Write immediately, don't wait for shell exit
setopt EXTENDED_HISTORY           # Record timestamp and duration

# History quality options
setopt HIST_IGNORE_DUPS           # Don't record duplicate consecutive commands
setopt HIST_IGNORE_ALL_DUPS       # Delete old duplicates when adding new
setopt HIST_FIND_NO_DUPS          # Don't show duplicates when searching
setopt HIST_EXPIRE_DUPS_FIRST     # Expire duplicates first when trimming
setopt HIST_REDUCE_BLANKS         # Remove superfluous blanks
setopt HIST_VERIFY                # Show command with history expansion before running 

# --- FZF & FD INTEGRATION ---
if command -v fzf >/dev/null; then
  source <(fzf --zsh)

  _fd_flags="--hidden --follow --strip-cwd-prefix --exclude .git --exclude node_modules --exclude .cache --exclude Library"

  export FZF_DEFAULT_COMMAND="fd $_fd_flags"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="fd --type d $_fd_flags"
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
fi

# --- ALIASES ---
alias vim='nvim'
alias cat='bat'
alias :q="exit"

# man pages through bat (syntax-highlighted; -c keeps colors intact)
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# bat theme for man/cat/fzf previews: keep exactly one uncommented, then `reload`
# export BAT_THEME="Colddark-Dark"
# Custom mix: Kanagawa base + Rose Pine accents + Catppuccin pops
# (~/.config/bat/themes/KanagawaMix.tmTheme, built with bat cache --build)
# export BAT_THEME="KanagawaMix"
# Custom mix 2: Kanagawa base + Catppuccin Mocha accents
# (~/.config/bat/themes/KanagawaMocha.tmTheme, built with bat cache --build)
export BAT_THEME="KanagawaMocha"
alias zshconfig="nvim ~/.zshrc"
alias reload="source ~/.zshrc"
alias ls='ls --color=auto'
alias ..='cd ..'
# alias lvim="NVIM_APPNAME=lazyvim nvim"
lvim() {
    NVIM_APPNAME=lazyvim nvim "$@"
}
# mkcd: make directory and cd into it
mkcd() {
    mkdir -p "$@" && cd "$1"
}
alias pip='python3 -m pip'

# --- YT-DLP ---
function transmogstring()
{
out=$1
foreach tr (invidious.instances.go.here separated.by.spaces)
do out=${out/${~tr}/youtu.be}
done
echo $out
}
function yd()
{
tmtext=$(transmogstring $1)
yt-dlp --sub-langs all,-live_chat --embed-subs --embed-chapters --progress --no-mtime --paths home:~/Downloads $tmtext
}
function yd1080p()
{
tmtext=$(transmogstring $1)
yt-dlp -f 'bv*[height<=1080]+ba' --sub-langs all,-live_chat --embed-subs --embed-chapters --progress --no-mtime --paths home:~/Downloads $tmtext
}

# --- PYENV ---
export PYENV_ROOT="$HOME/.pyenv"

[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"

if command -v pyenv >/dev/null; then
  eval "$(pyenv init -)"
else
  print -u2 "pyenv not found — skipping pyenv init"
fi

# --- CURSOR ---
# Steady block, restored on every prompt (survives nvim/fzf/exit + Ghostty integration)
precmd() { print -n '\e[2 q' }
precmd
