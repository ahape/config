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
autoload -Uz compinit
# Trust the cached dump and rebuild it at most once a day. compinit does
# not rewrite an unchanged dump, so touch it to restart the clock.
# Delete ~/.zcompdump to force a rebuild (for example after installing
# a tool that adds completions).
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
  [[ -f ~/.zcompdump ]] && touch ~/.zcompdump
else
  compinit -C
fi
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
