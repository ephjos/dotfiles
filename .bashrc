# ephjos.rc — portable shell bootstrap
# source from .bashrc (or run: bash ephjos.rc)
# auto-installs missing fzf/fnm/sdkman; set EPHJOS_RC_INSTALL=0 to skip

# local arguments
[[ -f "$HOME/.arg" ]] && source "$HOME/.arg"

[[ -n "${EPHJOS_RC_LOADED:-}" ]] && return 0
EPHJOS_RC_LOADED=1

_eph_has() { command -v "$1" >/dev/null 2>&1; }
_eph_bin() { type -P "$1" 2>/dev/null; }
_eph_want_install() { [[ "${EPHJOS_RC_INSTALL:-1}" != "0" ]]; }

# :vars
export BASH_SILENCE_DEPRECATION_WARNING=1
export BROWSER="brave"
export EDITOR="$(_eph_bin nvim || _eph_bin vim || _eph_bin vi || echo vim)"
export FILE="yazi"
export FZF_DEFAULT_COMMAND="rg --files --hidden --no-heading --follow --glob '!.git'"
export LESSHISTFILE=-
export MallocNanoZone=0

export BIN="$HOME/.local/bin"
export DESKTOP="$HOME/Desktop"
export DOCUMENTS="$HOME/Documents"
export DOWNLOAD="$HOME/Downloads"
export ICLOUD="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
export MUSIC="$HOME/Music"
export PICTURES="$HOME/Pictures"
export PUBLICSHARE="$HOME/Public"
export TEMPLATES="$HOME/Templates"
export VIDEOS="$HOME/Videos"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_DESKTOP_DIR="$DESKTOP"
export XDG_DOCUMENTS_DIR="$DOCUMENTS"
export XDG_DOWNLOAD_DIR="$DOWNLOAD"
export XDG_MUSIC_DIR="$MUSIC"
export XDG_PICTURES_DIR="$PICTURES"
export XDG_PUBLICSHARE_DIR="$PUBLICSHARE"
export XDG_TEMPLATES_DIR="$TEMPLATES"
export XDG_VIDEOS_DIR="$VIDEOS"
export TERMINAL="ghostty"

export ADB_VENDOR_KEY="$XDG_CONFIG_HOME/android"
export ANDROID_SDK_HOME="$XDG_CONFIG_HOME/android"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export CUDA_CACHE_PATH="$XDG_CACHE_HOME/nv"
export DOCKER_CONFIG="$XDG_DATA_HOME/docker"
export FNM_DIR="$XDG_DATA_HOME/fnm"
export FZF_HOME="$XDG_DATA_HOME/fzf"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export GOPATH="$XDG_DATA_HOME/go"
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"
export HISTFILE="$XDG_DATA_HOME/history"
export INPUTRC="$XDG_CONFIG_HOME/.inputrc"
export NODE_REPL_HISTORY="$XDG_DATA_HOME/node_repl_history"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export PARALLEL_HOME="$XDG_DATA_HOME/parallel"
export PLTUSERHOME="$XDG_DATA_HOME/racket"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export SCREENSHOTS="$PICTURES/screenshots"
export SDKMAN_DIR="$HOME/.sdkman"
export STACK_ROOT="$XDG_DATA_HOME/stack"
export VSCODE_PORTABLE="$XDG_DATA_HOME/vscode"
export WALLPAPER="$XDG_DATA_HOME/wallpaper.png"
export WEECHAT_HOME="$XDG_CONFIG_HOME/weechat"
export WGETRC="$XDG_CONFIG_HOME/wget/wgetrc"
export XAUTHORITY="${XDG_RUNTIME_DIR:-/tmp}/Xauthority"
export _JAVA_OPTIONS="-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"

if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
  export GTK_THEME=Adwaita:dark
  export GTK_USE_PORTAL=1
  export GTK_APPLICATION_PREFER_DARK_THEME=1
  export QT_QPA_PLATFORMTHEME=qt5ct
fi

export NEWT_COLORS='
actbutton=#282828,#d65d0e
actcheckbox=#ebdbb2,#d65d0e
actcompactbutton=#282828,#d65d0e
actentry=#282828,#d65d0e
actlistbox=#d65d0e,#282828
actsellistbox=#282828,#d65d0e
acttextbox=#fabd2f,#d65d0e
border=#d5c4a1,#282828
button=#282828,#d65d0e
checkbox=#ebdbb2,#282828
compactbutton=#ebdbb2,#504945
disentry=#928374,#282828
emptyscale=#000000,#504945
entry=#ebdbb2,#282828
fullscale=#000000,#d65d0e
helpline=#d5c4a1,#504945
label=#d5c4a1,#282828
listbox=#ebdbb2,#282828
root=#ebdbb2,#282828
roottext=#d5c4a1,#282828
sellistbox=#ebdbb2,#d65d0e
textbox=#ebdbb2,#282828
title=#d65d0e,#282828
window=#ebdbb2,#282828
'

# :path
addpath() { [[ ":$PATH:" != *":$1:"* ]] && export PATH="$PATH:$1"; return 0; }

addpath "$BIN"
addpath "/usr/local/bin"
addpath "/usr/local/sbin"
addpath "/bin"
addpath "/sbin"
addpath "/usr/bin"
addpath "/usr/sbin"
addpath "./node_modules/.bin"
addpath "$HOME/.local/share/npm/bin"
addpath "$CARGO_HOME/bin"
addpath "$FZF_HOME/bin"
addpath "$FNM_DIR"

# :inits
mkdir -p "$(dirname "$HISTFILE")" 2>/dev/null

if [[ ! -f "$WGETRC" ]] && mkdir -p "$(dirname "$WGETRC")" 2>/dev/null; then
  echo 'hsts-file = '"$XDG_CACHE_HOME"'/wget-hsts' > "$WGETRC"
fi

# brew
if [[ -x "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x "/usr/local/bin/brew" ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# gnu coreutils
if _eph_has brew; then
  HOMEBREW_PREFIX="$(brew --prefix)"
  for d in "$HOMEBREW_PREFIX"/opt/*/libexec/gnubin; do
    [[ -d "$d" ]] && export PATH="$d:$PATH"
  done
  for d in "$HOMEBREW_PREFIX"/opt/*/libexec/gnuman; do
    [[ -d "$d" ]] && export MANPATH="$d:$MANPATH"
  done
fi

# dotfiles
if [[ -e "$HOME/repos/dotfiles" ]]; then
  git --git-dir="$HOME/repos/dotfiles/.git" --work-tree="$HOME" \
    config --local status.showUntrackedFiles no
fi

# fzf
for _fzf_kb in \
  "$FZF_HOME/shell/key-bindings.bash" \
  /usr/share/fzf/shell/key-bindings.bash \
  /usr/share/doc/fzf/examples/key-bindings.bash \
  /opt/homebrew/opt/fzf/shell/key-bindings.bash \
  /usr/local/opt/fzf/shell/key-bindings.bash; do
  if [[ -f "$_fzf_kb" ]]; then
    source "$_fzf_kb"
    break
  fi
done
unset _fzf_kb

if ! _eph_has fzf && _eph_want_install; then
  git clone --depth 1 https://github.com/junegunn/fzf.git "$FZF_HOME" && \
    "$FZF_HOME/install" --bin && \
    [[ -f "$FZF_HOME/shell/key-bindings.bash" ]] && \
    source "$FZF_HOME/shell/key-bindings.bash"
fi

# fnm
if _eph_has fnm; then
  eval "$(fnm env)"
elif _eph_want_install; then
  mkdir -p "$FNM_DIR"
  curl -fsSL https://fnm.vercel.app/install | \
    bash -s -- --install-dir "$FNM_DIR" --skip-shell
  _eph_has fnm && eval "$(fnm env)"
fi

# ruby
_eph_has ruby && addpath "$(ruby -e 'print Gem.user_dir' 2>/dev/null)/bin"

# sdkman
if [[ ! -f "$HOME/.sdkman/bin/sdkman-init.sh" ]] && _eph_want_install; then
  curl -s "https://get.sdkman.io" | bash
fi
if [[ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
  source "$HOME/.sdkman/bin/sdkman-init.sh"
fi

# go
_eph_has go && go telemetry off

# keychain
if _eph_has keychain; then
  eval "$(keychain --eval --quiet --nogui \
    $(find "$HOME/.ssh" -name '*.pub' 2>/dev/null | sed 's/\.pub$//' | tr '\n' ' '))"
fi

# inputrc
if [[ ! -f "$INPUTRC" ]] && mkdir -p "$(dirname "$INPUTRC")" 2>/dev/null; then
  cat > "$INPUTRC" <<'EOF'
set editing-mode vi
$if mode=vi
set keymap vi-command
# these are for vi-command mode
Control-l: clear-screen
set keymap vi-insert
# these are for vi-insert mode
Control-l: clear-screen
$endif
EOF
fi

# android
if [[ -d "$HOME/Android/Sdk" ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk"
  export ANDROID_SDK_ROOT="$ANDROID_HOME"
  export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
fi

# :prompt
_eph_reset="\[\e[0m\]"

if [[ "${TERM:-}" == "xterm-ghostty" ]]; then
  _eph_red="\[\e[38;2;251;73;52m\]"
  _eph_orange="\[\e[38;2;254;128;25m\]"
  _eph_purple="\[\e[38;2;211;134;155m\]"
  _eph_green="\[\e[38;2;184;187;38m\]"
else
  _eph_red="\[\e[38;5;203m\]"
  _eph_orange="\[\e[38;5;208m\]"
  _eph_purple="\[\e[38;5;175m\]"
  _eph_green="\[\e[38;5;142m\]"
fi

if [[ "$(id -u)" -eq 0 ]]; then
  PS1="${_eph_red}\u${_eph_reset}@${_eph_purple}\H${_eph_reset} ${_eph_red}\w${_eph_reset} # "
else
  PS1="${_eph_orange}\u${_eph_reset}@${_eph_purple}\H${_eph_reset} ${_eph_green}\w${_eph_reset} \$ "
fi

unset _eph_reset _eph_red _eph_orange _eph_purple _eph_green

# :functions
e_installed() {
  if [[ $# -ne 1 ]]; then
    echo "usage: e_installed PROGRAM"; return 0
  fi
  if ! _eph_has "$1"; then
    echo "$1 not installed"; return 1
  fi
}

vim() {
  if _eph_has nvim; then nvim "$@"
  elif type -P vim >/dev/null 2>&1; then command vim "$@"
  elif type -P vi >/dev/null 2>&1; then command vi "$@"
  else echo "nvim/vim/vi not installed"; return 1
  fi
}

vimdiff() {
  if _eph_has nvim; then nvim -d "$@"
  elif type -P vim >/dev/null 2>&1; then command vim -d "$@"
  elif type -P vi >/dev/null 2>&1; then command vi -d "$@"
  else echo "nvim/vim/vi not installed"; return 1
  fi
}

copy() {
  if _eph_has wl-copy; then wl-copy "$@"
  elif _eph_has xclip; then xclip -selection clipboard "$@"
  elif _eph_has xsel; then xsel --clipboard --input "$@"
  elif _eph_has pbcopy; then pbcopy "$@"
  else echo "no clipboard tool (wl-copy/xclip/xsel/pbcopy) installed"; return 1
  fi
}

paste() {
  if _eph_has wl-paste; then wl-paste "$@"
  elif _eph_has xclip; then xclip -selection clipboard -o "$@"
  elif _eph_has xsel; then xsel --clipboard --output "$@"
  elif _eph_has pbpaste; then pbpaste
  else echo "no clipboard tool (wl-paste/xclip/xsel/pbpaste) installed"; return 1
  fi
}

if ls --color=auto --group-directories-first -d / >/dev/null 2>&1; then
  EPHJOS_LS_FLAGS=(-a --color=auto --group-directories-first)
elif [[ "$(uname)" == "Darwin" ]] && ls -G -d / >/dev/null 2>&1; then
  EPHJOS_LS_FLAGS=(-a -G)
else
  EPHJOS_LS_FLAGS=(-a)
fi

l()  { ls "${EPHJOS_LS_FLAGS[@]}" "$@"; }
ll() { ls "${EPHJOS_LS_FLAGS[@]}" -l "$@"; }
lc() { ls "${EPHJOS_LS_FLAGS[@]}" -lC "$@"; }

gs() {
  e_installed git || return 1
  git status -sb "$@"
}

gsv() {
  e_installed git || return 1
  git status -vvb "$@"
}

gd() {
  e_installed git || return 1
  git diff --color-words "$@"
}

gl() {
  e_installed git || return 1
  git log --graph --abbrev-commit --decorate --date=relative --all "$@"
}

gci() {
  e_installed git || return 1
  e_installed fzf || return 1
  git status &>/dev/null || { echo "Not in a git repo"; return 0; }
  git branch -a | cut -d' ' -f2- | xargs -I{} basename {} | sort | uniq | \
    fzf -0 --reverse --prompt "Checkout ($(git branch --show-current)): " \
    --preview "git diff --color=always HEAD {}" --preview-window up | \
    xargs -I{} git checkout {}
}

dots() {
  if [[ -e "$HOME/repos/dotfiles" ]]; then
    e_installed git || return 1
    git --git-dir="$HOME/repos/dotfiles/.git" --work-tree="$HOME" "$@"
  else
    echo "Must clone github.com/ephjos/dotfiles to ~/repos/dotfiles"
    return 1
  fi
}

sudosu() { sudo -E bash; }

e_clean() { sudo rm -rfv "${XDG_CACHE_HOME:-$HOME/.cache}" "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"; }

e_reset_nvim() {
  rm -rfv "${XDG_CACHE_HOME:-$HOME/.cache}/nvim" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/lazy-lock.json" \
    "${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
}

e_col() {
  if column -t -o " " </dev/null >/dev/null 2>&1; then
    column -t -o " "
  else
    column -t
  fi
}

val() {
  e_installed valgrind || return 1
  valgrind -v --leak-check=full --track-origins=yes --show-leak-kinds=all "$@"
}

e_tree() {
  e_installed tree || return 1
  tree -C -I '*node*|*venv*|*cache*|*dist*|*CMakeFiles*|*Target*|*target*' "$@"
}

brpl() {
  e_installed fzf || return 1
  fzf --print-query --multi --preview='bash -c {q}' --preview-window=up:70
}

e_bs() {
  e_installed browser-sync || return 1
  browser-sync start --no-notify --no-ui --no-open --ignore '**/.*' -sw
}

e_setbg() {
  if [[ $# -eq 1 ]]; then
    cp "$1" "$WALLPAPER"
    _eph_has notify-send && notify-send -i "$WALLPAPER" "Wallpaper changed."
  fi
  if _eph_has hyprpaper; then
    _eph_has killall && killall hyprpaper
    hyprpaper &
  else
    echo "hyprpaper not installed"
    return 1
  fi
}

# local overrides
[[ -f "$HOME/.opt" ]] && source "$HOME/.opt"

return 0 2>/dev/null || true
