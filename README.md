# Dotfiles

Personal zsh and tmux setup for macOS and Ubuntu.

## Quick Start

Clone the repo, then run the installer:

```sh
git clone git@github.com:<your-user>/dotfiles.git ~/projects/dotfiles
cd ~/projects/dotfiles
./scripts/install.sh --profile auto
```

On a fresh Ubuntu machine, install system packages too:

```sh
./scripts/install.sh --profile ubuntu --install-packages
```

On macOS:

```sh
./scripts/install.sh --profile macos --install-packages
```

Preview all file operations first:

```sh
./scripts/install.sh --profile auto --dry-run
```

## What It Does

- Detects or accepts a profile: `macos`, `ubuntu`, or `generic`
- Installs shell dependencies unless `--no-deps` is passed:
  `oh-my-zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, and `powerlevel10k`
- Optionally installs system packages with `--install-packages`
- Writes `~/.config/dotfiles/env.zsh`
- Copies zsh, Powerlevel10k, and tmux files into `$HOME`
- Backs up existing target files as `*.backup.YYYYMMDDHHMMSS`
- If an old `.zshrc` is backed up, extracts non-style local settings into
  `~/.zshrc.local` or `~/.zshrc.local.candidate`

## Existing `.zshrc`

The installer does not overwrite an existing `.zshrc` in place.

If `~/.zshrc` already exists, it is renamed first:

```text
~/.zshrc.backup.YYYYMMDDHHMMSS
```

Then this repo copies its managed zsh entrypoint into place:

```text
~/projects/dotfiles/home/.zshrc -> ~/.zshrc
```

After that, the installer extracts local settings from the backup:

- kept in `~/.zshrc.local`: environment variables, PATH additions, aliases, and functions
- commented for review: prompt, theme, completion style, framework init, conda, inline passwords,
  and token-looking variables

The intent is:

- repo `.zshrc` owns display and shell UX: prompt, Powerlevel10k, oh-my-zsh, completion init,
  completion style, history defaults, keybinding defaults
- `~/.zshrc.local` owns machine-local behavior: private environment variables, aliases,
  PATH additions, work-specific SSH shortcuts, host-specific functions

If `~/.zshrc.local` already exists, the installer will not overwrite it. It writes:

```text
~/.zshrc.local.candidate
```

Review that file and copy only the lines you want.

## Files

- `home/`: files copied into `$HOME`
- `profiles/`: platform-specific shell snippets copied through `~/.config/dotfiles/env.zsh`
- `scripts/install.sh`: installer and backup manager
- `docs/`: notes

## Common Commands

Install without downloading shell dependencies:

```sh
./scripts/install.sh --profile ubuntu --no-deps
```

Re-run after pulling updates:

```sh
git pull
./scripts/install.sh --profile auto --no-deps
```

Use symlinks instead of copies for development:

```sh
./scripts/install.sh --profile auto --link
```

Merge useful lines from an existing `.zshrc`:

```sh
./scripts/merge-zshrc.sh ~/.zshrc.backup.YYYYMMDDHHMMSS
vim ~/.zshrc.local
```

Change the default shell after installing `zsh`:

```sh
chsh -s "$(command -v zsh)"
```

## Profiles

The installer writes the selected profile to:

```sh
~/.config/dotfiles/env.zsh
```

`home/.zshrc` loads that file and then sources:

- `profiles/macos.zsh`
- `profiles/ubuntu.zsh`
- `profiles/generic.zsh` if you add one later

## Local Secrets

Put machine-specific aliases, private tokens, and SSH shortcuts in:

```sh
~/.zshrc.local
```

Use `home/.zshrc.local.example` as a template. This file is not installed or tracked.

If a machine already has a `.zshrc`, the installer backs it up before copying this repo config.
It then extracts the old file into `~/.zshrc.local` when that file does not exist.
If `~/.zshrc.local` already exists, it writes `~/.zshrc.local.candidate` instead.

The merge rule is:

- repo `.zshrc`: prompt, completion init, theme, key UI, tmux/p10k integration
- local `.zshrc.local`: environment variables, PATH additions, aliases, functions,
  machine-specific SSH shortcuts
- commented for review: inline passwords, token-looking variables, conda, and
  style/framework settings that conflict with the repo

## Notes

- Conda is intentionally not configured.
- GitHub CLI, Git config, and Ghostty are intentionally out of scope.
- tmux clipboard uses `wl-copy`, `xclip`, or `xsel` on Linux when available.
- `~/.zshrc.local` is intentionally not installed or tracked.
