# Login environment for sh, bash, and zsh. Must stay valid for dash.
# Interactive settings live in .commonrc. Do not source rc files from here.

if [ -n "${DOTFILES_PROFILE_LOADED:-}" ]; then
  return 0
fi
export DOTFILES_PROFILE_LOADED=1

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Insert at the front of PATH. Skip directories that are missing or already listed.
prepend_path() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

# Last existing directory ends up first.
prepend_path "/usr/local/microsoft/powershell/7"
prepend_path "$HOME/Projects/llmchat/bin"
prepend_path "$HOME/.grok/bin"
prepend_path "$HOME/.opencode/bin"
prepend_path "$HOME/.dotnet/tools"
prepend_path "$HOME/.dotnet"
prepend_path "$HOME/.local/bin"
prepend_path "$HOME/bin"
unset -f prepend_path
export PATH

export EDITOR=nvim
export NVM_DIR="$HOME/.nvm"
export DOTNET_ROOT="$HOME/.dotnet"
# Tells SSH tools in this shell where to find the SSH agent.
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/openssh_agent"
# NOTE ^^^
# For fresh WSL envs, run the one-time command
# ```systemctl --user enable --now ssh-agent.socket```
# so that systemd creates that socket on every login and starts
# ssh-agent.service on first use.

# WSL has no Linux browser handler by default. Hand URLs to the Windows
# default browser instead: gh and xdg-open both honor $BROWSER.
# explorer.exe opens URLs too but exits 1 on success, which callers such
# as gh report as failure, so use rundll32's URL handler (exits 0).
if [ -z "${BROWSER:-}" ] && [ -n "${WSL_DISTRO_NAME:-}" ] && [ -x /mnt/c/Windows/System32/rundll32.exe ]; then
  export BROWSER="/mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler"
fi

if [ -f "$HOME/.profile.local" ]; then
  . "$HOME/.profile.local"
fi
if [ -f "$HOME/.profile.secrets" ]; then
  . "$HOME/.profile.secrets"
fi
