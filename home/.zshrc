. "$HOME/.local/share/../bin/env"

# Reuse the bash setup in ~/.config/bash (envs, aliases, functions)
source ~/.config/bash/envs
[[ $- != *i* ]] && return

source ~/.config/bash/aliases
for f in ~/.config/bash/fns/*; do source "$f"; done
[[ -r ~/.bashrc.secrets ]] && source ~/.bashrc.secrets

# History
HISTFILE=~/.zsh_history
HISTSIZE=32768
SAVEHIST=$HISTSIZE
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_DUPS

# Completion and emacs-style line editing (like bash/readline)
autoload -Uz compinit && compinit
bindkey -e

# Tool inits (zsh versions of ~/.config/bash/init)
command -v mise &> /dev/null && eval "$(mise activate zsh)"
[[ ${TERM:-} != "dumb" ]] && command -v starship &> /dev/null && eval "$(starship init zsh)"
command -v zoxide &> /dev/null && eval "$(zoxide init zsh)"
if command -v fzf &> /dev/null; then
  [[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
fi

# fetch spins your configured fastfetch picture until a key is pressed
alias fetch='skullfetch'
export PATH="$HOME/.config/emacs/bin:$PATH:/opt/010editor"

# fastfetch on new Ghostty windows (interactive shells only)
if [[ -o interactive && "$TERM_PROGRAM" == "ghostty" && -z "$FASTFETCH_SHOWN" ]]; then
  export FASTFETCH_SHOWN=1
  fastfetch
fi

