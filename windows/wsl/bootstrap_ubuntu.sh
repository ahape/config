#!/bin/bash

set -euo pipefail

echo "Starting Ubuntu Bootstrap..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
DOTFILES_DIR="$REPO_DIR/common"

if [ ! -d "$DOTFILES_DIR" ]; then
    echo "Could not find dotfiles directory: $DOTFILES_DIR" >&2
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

link_directory_contents() {
    local src_dir=$1
    local dest_dir=$2
    local entry

    if [ ! -d "$src_dir" ]; then
        return
    fi

    mkdir -p "$dest_dir"

    shopt -s nullglob
    for entry in "$src_dir"/*; do
        link_file "$entry" "$dest_dir/$(basename "$entry")"
    done
    shopt -u nullglob
}

install_gitconfig() {
    local ps_script="$DOTFILES_DIR/git/bootstrap_gitconfig.ps1"
    echo "Configuring git..."

    if command -v pwsh >/dev/null 2>&1; then
        echo "Running bootstrap_gitconfig.ps1 with pwsh..."
        pwsh -NoProfile -File "$ps_script" -Platform WSL
    elif command -v python3 >/dev/null 2>&1; then
        echo "pwsh not found; generating git config with python3..."
        python3 - "$DOTFILES_DIR/git/config-settings.csv" "$HOME" << 'EOF'
import csv
import os
import subprocess
import sys

csv_path = sys.argv[1]
home = sys.argv[2]
target = os.path.join(home, ".config", "git", "generated.gitconfig")
home_gitconfig = os.path.join(home, ".gitconfig")

os.makedirs(os.path.dirname(target), exist_ok=True)
if os.path.exists(target):
    os.remove(target)

with open(csv_path, newline="", encoding="utf-8") as f:
    reader = csv.reader(f, skipinitialspace=True)
    header = [h.strip().strip('"') for h in next(reader)]
    k_idx, v_idx, e_idx = header.index("key"), header.index("value"), header.index("env")
    applied = 0
    for row in reader:
        if not row:
            continue
        key = row[k_idx].strip()
        val = row[v_idx].strip()
        env = row[e_idx].strip()
        if env and env != "WSL":
            continue
        val = val.replace("$HOME", home)
        subprocess.run(["git", "config", "--file", target, key, val], check=True)
        applied += 1

target_posix = target.replace("\\", "/")
res = subprocess.run(["git", "config", "--file", home_gitconfig, "--get", "include.path"], capture_output=True, text=True)
if res.stdout.strip() != target_posix:
    subprocess.run(["git", "config", "--file", home_gitconfig, "include.path", target_posix], check=True)

print(f"Generated {target} for WSL ({applied} settings applied)")
print(f"Included from {home_gitconfig}")
EOF
    else
        echo "Warning: neither pwsh nor python3 is available to generate git config." >&2
        return 1
    fi
}

echo "Updating apt repositories and installing packages..."
sudo apt-get update
sudo apt-get install -y git neovim tmux zsh xdg-utils

if command -v zsh >/dev/null 2>&1; then
    zsh_path="$(command -v zsh)"
    current_shell="$(getent passwd "$USER" | cut -d: -f7)"
    if [ "$current_shell" != "$zsh_path" ]; then
        echo "Changing default shell to zsh..."
        chsh -s "$zsh_path" || echo "Failed to change shell. You may need to run 'chsh -s $zsh_path' manually."
    fi
fi

echo "Setting up dotfiles from common/..."

mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/share/nvim/site"
mkdir -p "$HOME/.nuget/NuGet"

link_file "$DOTFILES_DIR/shell/.profile" "$HOME/.profile"
link_file "$DOTFILES_DIR/shell/.bash_profile" "$HOME/.bash_profile"
link_file "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/shell/.commonrc" "$HOME/.commonrc"
link_file "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
link_file "$DOTFILES_DIR/zsh/.zprofile" "$HOME/.zprofile"
link_file "$DOTFILES_DIR/zsh/.zshenv" "$HOME/.zshenv"
link_file "$DOTFILES_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"
link_file "$DOTFILES_DIR/screen/.screenrc" "$HOME/.screenrc"
link_file "$DOTFILES_DIR/git/.gitignore_common" "$HOME/.gitignore_common"
link_file "$DOTFILES_DIR/git/.gitignore_common" "$HOME/.gitignore-global"
link_file "$DOTFILES_DIR/git/.gitignore_csharp" "$HOME/.gitignore_csharp"
link_file "$DOTFILES_DIR/git/.gitignore_nodejs" "$HOME/.gitignore_nodejs"
link_file "$DOTFILES_DIR/git/.gitignore_python" "$HOME/.gitignore_python"
link_file "$DOTFILES_DIR/git/.gitignore_agentic" "$HOME/.gitignore_agentic"
link_file "$DOTFILES_DIR/editorconfig/.editorconfig" "$HOME/.editorconfig"

link_file "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
link_directory_contents "$DOTFILES_DIR/nvim/ftdetect" "$HOME/.local/share/nvim/site/ftdetect"
link_directory_contents "$DOTFILES_DIR/nvim/syntax" "$HOME/.local/share/nvim/site/syntax"
link_file "$DOTFILES_DIR/mgba" "$HOME/.config/mgba"

link_file "$DOTFILES_DIR/nuget/nuget.config" "$HOME/.nuget/NuGet/NuGet.Config"

mkdir -p "$HOME/.local/bin"
link_file "$SCRIPT_DIR/bin/browse.sh" "$HOME/.local/bin/browse.sh"

install_gitconfig

echo "=========================================="
echo "Bootstrap complete!"
echo "Please restart your terminal or log out and log back in for shell changes (like Zsh) to take effect."
echo "=========================================="
