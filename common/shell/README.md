# Shell startup

Login shells load environment from `.profile`. Interactive bash and zsh then load `.commonrc`. A non-login interactive shell sources `.profile` only when `DOTFILES_PROFILE_LOADED` is unset.

`patch_shell_env_links.sh` at the repo root symlinks these files into `$HOME`. It backs up an existing file before replacing it. `~/.profile.secrets` stays in `$HOME` and is never committed.

```mermaid
flowchart TD
  subgraph login [Login]
    sh["sh or dash"] --> profile[".profile"]
    bashLogin["bash"] --> bashProfile[".bash_profile"]
    bashProfile --> profile
    bashProfile --> bashrc[".bashrc"]
    zshLogin["zsh"] --> zprofile[".zprofile"]
    zprofile --> profile
    zshLogin --> zshrc[".zshrc"]
  end
  subgraph interactive [Interactive non-login]
    bashI["bash"] --> bashrc
    zshI["zsh"] --> zshrc
  end
  bashrc --> profileGuard[".profile if not loaded"]
  zshrc --> profileGuard
  bashrc --> commonrc[".commonrc"]
  zshrc --> commonrc
  profile --> secrets[".profile.secrets"]
```

- `.profile` is POSIX. It sets PATH, Homebrew, `EDITOR`, `NVM_DIR`, `DOTNET_ROOT`, and on WSL `$BROWSER` (`browse.sh`, which opens files and URLs in the Windows default browser), then sources `~/.profile.local` and `~/.profile.secrets` when those files exist.
- `.commonrc` is bash and zsh only: aliases, `dircolors`, `lesspipe`, and `nvm.sh`.
- `.bash_profile` sources `.profile`, then `.bashrc`. `.bashrc` holds bash history, the prompt, and bash completion.
- `.zprofile` and `.zshrc` live in `common/zsh/`. They keep zsh path deduping, completion, and history.
