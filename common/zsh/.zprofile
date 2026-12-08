# zsh login env. PATH and other exports live in .profile.

if [ -f "$HOME/.profile" ]; then
  . "$HOME/.profile"
fi

typeset -U path

if [ -f "$HOME/.zprofile.local" ]; then
  . "$HOME/.zprofile.local"
fi
if [ -f "$HOME/.zprofile.secrets" ]; then
  . "$HOME/.zprofile.secrets"
fi
