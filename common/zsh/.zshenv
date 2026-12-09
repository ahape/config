# Sourced for every zsh invocation, including scripts. Keep this minimal.
# Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc, which rescans all
# completion files because the grok fpath entry is added later in .zshrc.
# .zshrc runs compinit itself; skip the global one.
skip_global_compinit=1
