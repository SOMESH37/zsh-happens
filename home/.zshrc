# Shared by Linux and macOS. Plugins: antidote (~/.zsh_plugins.txt). Prompt: Starship.
# Environment variables (SDK paths) live in ~/.zshenv.
if [[ $OSTYPE == darwin* ]]; then
  ANTIDOTE_HOME_DIR=$(brew --prefix)/opt/antidote/share/antidote
  FZF_KEYBINDINGS=$(brew --prefix)/opt/fzf/shell/key-bindings.zsh
  [[ -r $CARGO_HOME/env ]] && source $CARGO_HOME/env
else
  ANTIDOTE_HOME_DIR=$HOME/.antidote
  # Fedora, Arch, then Debian/Ubuntu/Kali; the first one that exists
  for FZF_KEYBINDINGS in /usr/share/fzf/{shell/,}key-bindings.zsh /usr/share/doc/fzf/examples/key-bindings.zsh; do
    [[ -r $FZF_KEYBINDINGS ]] && break
  done
fi
[[ -d $HOME/dev/flutter/bin ]] && export PATH=$HOME/dev/flutter/bin:$PATH
[[ -n $ANDROID_HOME ]] && export PATH=$ANDROID_HOME/platform-tools:$PATH
export PATH=$PATH:$HOME/.local/bin

COMPLETION_WAITING_DOTS="true"
HIST_STAMPS="mm/dd/yyyy"

# Plugins
[[ -r $ANTIDOTE_HOME_DIR/antidote.zsh ]] && source $ANTIDOTE_HOME_DIR/antidote.zsh && antidote load

# fzf-tab settings (its README's common configuration).
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:*' switch-group '<' '>'

command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
# Only fzf's key bindings (Ctrl+T, Ctrl+R, Alt+C): `fzf --zsh` would also rebind Tab, and fzf-tab
# must be the last to bind Tab.
[[ -r $FZF_KEYBINDINGS ]] && source $FZF_KEYBINDINGS

if [[ $- == *i* ]] && command -v fastfetch >/dev/null; then
    clear && fastfetch
fi

# >>> android autocomplete >>>
#compdef android

_android_complete() {
    local -a completions
    local output
    output=$(android --complete "${words[@]:1:$CURRENT-1}" 2>/dev/null)
    if [[ -n "$output" ]]; then
        completions=(${(z)output})
        compadd -a completions
    fi
}
(( $+functions[compdef] )) && compdef _android_complete android
# <<< android autocomplete <<<

# >>> eza aliases >>>
if command -v eza >/dev/null 2>&1; then
  alias l='eza --hyperlink --group-directories-first --icons=auto'
  alias la='eza -la --hyperlink --group-directories-first --icons=auto --git'
  alias lt='eza -l --hyperlink --tree --level=2 --group-directories-first --icons=auto'
  alias ls='eza -l --hyperlink --sort=size --reverse --icons=auto'
  alias lm='eza -l --hyperlink --sort=modified --reverse --icons=auto --git'
fi
# <<< eza aliases <<<

# Lines for this machine only; that file is not part of the repo.
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
