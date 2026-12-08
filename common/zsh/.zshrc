# Interactive zsh. Login shells already sourced .profile from .zprofile.

if [ -z "${DOTFILES_PROFILE_LOADED:-}" ] && [ -f "$HOME/.profile" ]; then
  . "$HOME/.profile"
fi

typeset -U path
path=($path)

if [ -f "$HOME/.commonrc" ]; then
  . "$HOME/.commonrc"
fi

# Support for auto-completing `echo *oob<TAB>` to `echo FooBar`
[[ -d "$HOME/.grok/completions/zsh" ]] && fpath=("$HOME/.grok/completions/zsh" $fpath)
autoload -Uz compinit && compinit
zstyle ':completion:*' completer _expand _complete _match _ignored
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*:match:*' matcher 'm:{a-zA-Z}={A-Za-z}'

setopt NO_CASE_GLOB
setopt GLOB_COMPLETE

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt APPEND_HISTORY
bindkey '^R' history-incremental-search-backward
