#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
profile="auto"
install_packages="false"
install_deps="true"
dry_run="false"
merge_zshrc="true"
install_mode="copy"

usage() {
  cat <<'USAGE'
Usage: scripts/install.sh [options]

Options:
  --profile auto|macos|ubuntu  Select platform profile. Default: auto.
  --no-deps                    Do not install oh-my-zsh plugins or p10k.
  --install-packages           Install system packages with brew or apt.
  --no-merge-zshrc             Do not extract ~/.zshrc.local from an old zshrc.
  --link                       Symlink files instead of copying them.
  --dry-run                    Print actions without changing files.
  -h, --help                   Show help.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)
      profile="${2:?missing profile}"
      shift 2
      ;;
    --no-deps)
      install_deps="false"
      shift
      ;;
    --install-packages)
      install_packages="true"
      shift
      ;;
    --no-merge-zshrc)
      merge_zshrc="false"
      shift
      ;;
    --link)
      install_mode="link"
      shift
      ;;
    --dry-run)
      dry_run="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

detect_profile() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux) echo "ubuntu" ;;
    *) echo "generic" ;;
  esac
}

if [[ "$profile" == "auto" ]]; then
  profile="$(detect_profile)"
fi

case "$profile" in
  macos|ubuntu|generic) ;;
  *)
    echo "unsupported profile: $profile" >&2
    exit 2
    ;;
esac

run() {
  if [[ "$dry_run" == "true" ]]; then
    printf '+'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

backup_path() {
  local path="$1"
  printf '%s.backup.%s' "$path" "$(date +%Y%m%d%H%M%S)"
}

same_link() {
  local src="$1"
  local dest="$2"
  [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]
}

install_path() {
  local src="$1"
  local dest="$2"
  local __backup_var="${3:-}"
  local backup=""

  if [[ "$install_mode" == "link" ]] && same_link "$src" "$dest"; then
    echo "already linked: $dest"
    [[ -z "$__backup_var" ]] || printf -v "$__backup_var" '%s' ""
    return
  fi

  if [[ "$install_mode" == "copy" && -e "$dest" && ! -L "$dest" ]]; then
    if cmp -s "$src" "$dest" 2>/dev/null; then
      echo "already copied: $dest"
      [[ -z "$__backup_var" ]] || printf -v "$__backup_var" '%s' ""
      return
    fi
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    backup="$(backup_path "$dest")"
    echo "backup: $dest -> $backup"
    run mv "$dest" "$backup"
  fi

  if [[ "$install_mode" == "link" ]]; then
    echo "link: $dest -> $src"
    run ln -s "$src" "$dest"
  else
    echo "copy: $src -> $dest"
    if [[ -d "$src" ]]; then
      run cp -R "$src" "$dest"
    else
      run cp "$src" "$dest"
    fi
  fi

  if [[ -n "$__backup_var" ]]; then
    printf -v "$__backup_var" '%s' "$backup"
  fi
}

install_system_packages() {
  case "$profile" in
    macos)
      if ! command -v brew >/dev/null 2>&1; then
        echo "brew is not installed; install Homebrew first or skip --install-packages" >&2
        return 1
      fi
      run brew install zsh tmux git
      ;;
    ubuntu)
      run sudo apt update
      run sudo apt install -y zsh tmux git curl xclip wl-clipboard
      ;;
    generic)
      echo "package installation is not defined for generic profile" >&2
      ;;
  esac
}

clone_or_update() {
  local url="$1"
  local dest="$2"

  if [[ -d "$dest/.git" ]]; then
    echo "update: $dest"
    run git -C "$dest" pull --ff-only
  elif [[ -e "$dest" ]]; then
    echo "skip existing non-git path: $dest"
  else
    echo "clone: $url -> $dest"
    run git clone --depth=1 "$url" "$dest"
  fi
}

install_shell_deps() {
  clone_or_update https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  clone_or_update https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
  clone_or_update https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
  clone_or_update https://github.com/romkatv/powerlevel10k.git "$HOME/powerlevel10k"
}

write_env() {
  local config_dir="$HOME/.config/dotfiles"
  run mkdir -p "$config_dir"
  if [[ "$dry_run" == "true" ]]; then
    echo "+ write $config_dir/env.zsh"
    return
  fi
  {
    printf 'export DOTFILES_DIR=%q\n' "$repo_dir"
    printf 'export DOTFILES_PROFILE=%q\n' "$profile"
  } > "$config_dir/env.zsh"
}

merge_old_zshrc() {
  local old_zshrc="$1"
  local local_zshrc="$HOME/.zshrc.local"
  local candidate="$HOME/.zshrc.local.candidate"

  [[ -n "$old_zshrc" ]] || return 0
  if [[ "$merge_zshrc" != "true" ]]; then
    echo "zshrc merge: skipped by --no-merge-zshrc"
    echo "old zshrc backup kept at: $old_zshrc"
    return 0
  fi

  echo "zshrc merge: extracting local settings from $old_zshrc"
  echo "zshrc merge: repo .zshrc keeps prompt/theme/completion style authoritative"
  echo "zshrc merge: env vars, PATH additions, aliases, and functions are kept"
  echo "zshrc merge: secret-looking and style-conflicting lines are commented for review"

  if [[ "$dry_run" == "true" ]]; then
    if [[ -e "$local_zshrc" ]]; then
      echo "+ scripts/merge-zshrc.sh $old_zshrc $candidate"
      echo "zshrc merge: existing $local_zshrc would be kept; review candidate at $candidate"
    else
      echo "+ scripts/merge-zshrc.sh $old_zshrc $local_zshrc"
      echo "zshrc merge: would create $local_zshrc from the old .zshrc"
    fi
    return
  fi

  if [[ -e "$local_zshrc" ]]; then
    "$repo_dir/scripts/merge-zshrc.sh" "$old_zshrc" "$candidate"
    echo "zshrc merge: existing $local_zshrc kept"
    echo "zshrc merge: review candidate at $candidate and copy wanted lines manually"
  else
    "$repo_dir/scripts/merge-zshrc.sh" "$old_zshrc" "$local_zshrc"
    echo "zshrc merge: created $local_zshrc from old .zshrc"
    echo "zshrc merge: review commented lines before enabling them"
  fi
}

main() {
  echo "dotfiles: $repo_dir"
  echo "profile: $profile"
  echo "install mode: $install_mode"

  if [[ "$install_packages" == "true" ]]; then
    install_system_packages
  fi

  if [[ "$install_deps" == "true" ]]; then
    install_shell_deps
  fi

  write_env

  local old_zshrc_backup=""
  install_path "$repo_dir/home/.zshrc" "$HOME/.zshrc" old_zshrc_backup
  merge_old_zshrc "$old_zshrc_backup"
  install_path "$repo_dir/home/.zprofile" "$HOME/.zprofile"
  install_path "$repo_dir/home/.p10k.zsh" "$HOME/.p10k.zsh"
  install_path "$repo_dir/home/.tmux.conf" "$HOME/.tmux.conf"
  install_path "$repo_dir/home/.tmux.conf.local" "$HOME/.tmux.conf.local"
  install_path "$repo_dir/home/.tmux" "$HOME/.tmux"

  echo "done"
}

main "$@"
