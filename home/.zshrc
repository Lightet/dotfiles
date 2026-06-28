# Powerlevel10k instant prompt. Keep this near the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"
export UV_DEFAULT_INDEX="${UV_DEFAULT_INDEX:-https://pypi.tuna.tsinghua.edu.cn/simple}"
export PATH="$HOME/.local/bin:$PATH"

setopt histignorealldups
setopt sharehistory

bindkey -e

HISTSIZE=1000
SAVEHIST=1000
HISTFILE="$HOME/.zsh_history"

if [[ -r "$HOME/.config/dotfiles/env.zsh" ]]; then
  source "$HOME/.config/dotfiles/env.zsh"
else
  export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/projects/dotfiles}"
  case "$(uname -s)" in
    Darwin) export DOTFILES_PROFILE="${DOTFILES_PROFILE:-macos}" ;;
    Linux) export DOTFILES_PROFILE="${DOTFILES_PROFILE:-ubuntu}" ;;
    *) export DOTFILES_PROFILE="${DOTFILES_PROFILE:-generic}" ;;
  esac
fi

if [[ -r "$DOTFILES_DIR/profiles/$DOTFILES_PROFILE.zsh" ]]; then
  source "$DOTFILES_DIR/profiles/$DOTFILES_PROFILE.zsh"
fi

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME="robbyrussell"
DISABLE_MAGIC_FUNCTIONS="true"

zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' menu select=long
zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
  [[ -n "${LS_COLORS:-}" ]] && zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
fi

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#a0a0a0,underline"

_fix_cursor() { echo -ne '\e[2 q'; }
precmd_functions+=(_fix_cursor)

if [[ -r "$HOME/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source "$HOME/powerlevel10k/powerlevel10k.zsh-theme"
fi

[[ ! -r "$HOME/.p10k.zsh" ]] || source "$HOME/.p10k.zsh"

ssh_docker() {
  local host_num=$1
  shift
  ssh -t "${host_num}" "docker exec -it -e TERM=xterm-256color -e LC_ALL=C.UTF-8 being-h $@"
}

export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# Keep machine-specific aliases, tokens, SSH shortcuts, and private PATH entries here.
[[ ! -r "$HOME/.zshrc.local" ]] || source "$HOME/.zshrc.local"
