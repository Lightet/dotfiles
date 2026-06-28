if [[ -d /home/linuxbrew/.linuxbrew/bin ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
  export BROWSER="${BROWSER:-xdg-open}"
fi
