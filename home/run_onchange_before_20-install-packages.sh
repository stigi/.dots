#!/usr/bin/env bash
# Install the packages that these dotfiles use.
# chezmoi runs this script again each time its content changes.
set -e

# macOS: Homebrew
if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi
if [ -x /usr/local/bin/brew ]; then eval "$(/usr/local/bin/brew shellenv)"; fi
if command -v brew >/dev/null 2>&1; then
  # The apps (casks) and pam-reattach are for macOS only. Homebrew on Linux installs
  # only the other formulae. pam-reattach lets Touch ID for sudo work in tmux.
  # adopt: true takes over an app that was installed by hand before Homebrew.
  macos=''
  if [ "$(uname -s)" = Darwin ]; then
    macos='brew "pam-reattach"
cask "jordanbaird-ice", args: { adopt: true }
cask "secretive", args: { adopt: true }
cask "tinycast", args: { adopt: true }
cask "xcodes-app", args: { adopt: true }'
  fi
  brew bundle --no-upgrade --file=- <<BREWFILE
brew "asdf"
brew "chezmoi"
brew "fzf"
brew "gawk"
brew "gh"
brew "git"
brew "git-absorb"
brew "git-interactive-rebase-tool"
brew "git-lfs"
brew "neovim"
brew "ripgrep"
brew "starship"
brew "tmux"
brew "worktrunk"
brew "z"
$macos
BREWFILE
  exit 0
fi

# Debian and Ubuntu: apt. Install only the missing packages, so a run with
# all packages present needs no sudo. starship, z, interactive-rebase-tool and worktrunk
# have no apt package in Ubuntu; install them separately if you need them.
if command -v apt-get >/dev/null 2>&1; then
  missing=()
  for pkg in fzf gawk gh git git-absorb git-lfs neovim ripgrep tmux vim zsh; do
    dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" || missing+=("$pkg")
  done
  if [ ${#missing[@]} -eq 0 ]; then exit 0; fi

  echo "Installing with apt: ${missing[*]}"
  if ! { sudo apt-get update -q && sudo apt-get install -y -q "${missing[@]}"; }; then
    # Do not stop chezmoi apply: the dotfiles work without these packages.
    echo "warning: apt could not install: ${missing[*]}" >&2
    echo "warning: install them by hand, or run 'chezmoi state delete-bucket --bucket=scriptState' and 'chezmoi apply' again" >&2
  fi
  exit 0
fi
