export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

if [[ -r "$HOME/.config/dotfiles/env.zsh" ]]; then
  source "$HOME/.config/dotfiles/env.zsh"
fi

if [[ -n "${DOTFILES_DIR:-}" && -r "$DOTFILES_DIR/profiles/${DOTFILES_PROFILE:-generic}.zprofile" ]]; then
  source "$DOTFILES_DIR/profiles/${DOTFILES_PROFILE:-generic}.zprofile"
fi
