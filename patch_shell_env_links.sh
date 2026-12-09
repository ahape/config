#!/bin/bash

# Link common/shell and common/zsh into $HOME. Safe to re-run.
# Does not install packages or change the login shell.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$SCRIPT_DIR/common"

if [ ! -d "$DOTFILES_DIR/shell" ] || [ ! -d "$DOTFILES_DIR/zsh" ]; then
  echo "Could not find shell dotfiles under $DOTFILES_DIR" >&2
  exit 1
fi

next_backup_path() {
  local dest=$1
  local backup="${dest}.backup"
  local index=1

  while [ -e "$backup" ] || [ -L "$backup" ]; do
    backup="${dest}.backup.${index}"
    index=$((index + 1))
  done

  printf '%s\n' "$backup"
}

link_file() {
  local src=$1
  local dest=$2
  local existing_target
  local backup

  if [ ! -e "$src" ]; then
    echo "Source does not exist: $src" >&2
    exit 1
  fi

  if [ -L "$dest" ]; then
    existing_target="$(readlink -f "$dest" || true)"
    if [ "$existing_target" = "$src" ]; then
      echo "Already linked: $dest"
      return
    fi
  fi

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    backup="$(next_backup_path "$dest")"
    echo "Backing up existing $dest to $backup"
    mv "$dest" "$backup"
  fi

  echo "Linking $src -> $dest"
  ln -s "$src" "$dest"
}

link_file "$DOTFILES_DIR/shell/.profile" "$HOME/.profile"
link_file "$DOTFILES_DIR/shell/.bash_profile" "$HOME/.bash_profile"
link_file "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/shell/.commonrc" "$HOME/.commonrc"
link_file "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/zsh/.zprofile" "$HOME/.zprofile"
link_file "$DOTFILES_DIR/zsh/.zshenv" "$HOME/.zshenv"

echo "Shell links are in place. Open a new terminal to load them."
