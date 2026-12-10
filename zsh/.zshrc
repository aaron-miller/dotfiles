export EDITOR=nvim
export BROWSER=firefox

# Nix user profile on non-NixOS Linux (nix-darwin sets this up on macOS)
[[ $OSTYPE == linux* && -d ~/.nix-profile/bin ]] && export PATH="$HOME/.nix-profile/bin:$PATH"

export PATH="$HOME/.scripts:$PATH"

# machine-local settings, not committed (e.g. WT_BRANCH_PREFIX)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Disable Pi version update check on startup
export PI_SKIP_VERSION_CHECK=1

# enable Ctrl + R
bindkey -v
bindkey '^R' history-incremental-search-backward

# Completions from the home-manager profile (/etc/profiles on macOS, ~/.nix-profile on Linux)
for profile in /etc/profiles/per-user/$USER ~/.nix-profile; do
  [[ -d $profile/share/zsh/site-functions ]] && FPATH=$profile/share/zsh/site-functions:$FPATH
done

# completion
fpath=(~/.zfunc $fpath)
autoload -Uz compinit
# full scan once a day, otherwise reuse the dump (-C skips the security check)
if [[ ! -f ~/.zcompdump || -n $(find ~/.zcompdump -mmin +1440 2>/dev/null) ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache
zstyle ':completion:*' file-sort modification
zstyle ':completion:*' completer _extensions _complete

# aliases
source ~/.aliases

# functions
source ~/.functions

# suffix aliases, opens editor when typing out filename
alias -s html=w3m
alias -s txt=${EDITOR}
alias -s go=${EDITOR}
alias -s py=${EDITOR}
alias -s md=${EDITOR}
alias -s markdown=${EDITOR}
alias -s json=${EDITOR}
alias -s yaml=${EDITOR}
alias -s toml=${EDITOR}

# edit my current command line in my $EDITOR with <ctrl-x ctrl-e>
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

eval "$(starship init zsh)"

source <(fzf --zsh)

eval "$(devenv hook zsh -- --quiet)"

eval "$(direnv hook zsh)"

# must be sourced last so it can wrap the widgets bound above
for profile in /etc/profiles/per-user/$USER ~/.nix-profile; do
  if [[ -r $profile/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source $profile/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    break
  fi
done
