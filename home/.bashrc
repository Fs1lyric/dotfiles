# PATH and editor, needed even for non-interactive shells
source ~/.config/bash/envs

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# Aliases, functions, prompt and completions (~/.config/bash)
source ~/.config/bash/rc

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'


# Added by Antigravity CLI installer
export PATH="/home/lyric/.local/bin:$PATH"

. "$HOME/.local/share/../bin/env"
export PATH="$HOME/.config/emacs/bin:$PATH"
export PATH="$PATH:/opt/010editor" #ADDED BY 010 EDITOR
[[ -r ~/.bashrc.secrets ]] && source ~/.bashrc.secrets  # untracked: API keys, tokens

# >>> Codex installer >>>
export PATH="/home/lyric/.local/bin:$PATH"
# <<< Codex installer <<<


# fetch spins your configured fastfetch picture until a key is pressed
alias fetch='spinfetch "$HOME/.config/fastfetch/logo.png"'

# fastfetch: L picture in Ghostty/kitty, no picture where images can't show (tmux, tty, ssh)
ff() {
  if [[ -z $TMUX && -z $SSH_CONNECTION && ( $TERM == xterm-ghostty || $TERM == xterm-kitty ) ]]; then
    fastfetch "$@"
  else
    fastfetch --logo none "$@"
  fi
}
[[ $- == *i* && -z $CLAUDECODE ]] && ff
