### BEGIN HOMEBREW FOR APPLE SILICON
if [[ $(/usr/bin/uname -m) == "arm64" ]]; then
  if [[ -f /opt/homebrew/bin/brew ]]; then
    export HOMEBREW_PREFIX="/opt/homebrew";
    export HOMEBREW_CELLAR="/opt/homebrew/Cellar";
    export HOMEBREW_REPOSITORY="/opt/homebrew";
    export PATH="/opt/homebrew/bin:/opt/homebrew/sbin${PATH+:$PATH}";
    export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:";
    export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}";
  fi
fi
### END HOMEBREW

### BEGIN STRIPE
# All Stripe related shell configuration
# is at ~/.stripe/shellinit/zshrc and is
# persistently managed by Chef. You shouldn't
# remove this unless you don't want to load
# Stripe specific shell configurations.
#
# Feel free to add your customizations in this
# file (~/.zshrc) after the Stripe config
# is sourced.
if [[ -f ~/.stripe/shellinit/zshrc ]]; then
  source ~/.stripe/shellinit/zshrc
fi
### END STRIPE

# History setup
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

bindkey "^[[A" history-search-backward
bindkey "^[[B" history-search-forward

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

alias ls="eza --icons=always"

# Source the common configuration file if it exists
if [ -f "$HOME/.sharedrc" ]; then
  source "$HOME/.sharedrc"
fi

[[ -f "$HOMEBREW_PREFIX/opt/fzf/shell/completion.zsh" ]] && source "$HOMEBREW_PREFIX/opt/fzf/shell/completion.zsh"
[[ -f "$HOMEBREW_PREFIX/opt/fzf/shell/key-bindings.zsh" ]] && source "$HOMEBREW_PREFIX/opt/fzf/shell/key-bindings.zsh"

alias tmux="TERM=screen-256color-bce tmux"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"

alias lg='lazygit'
alias gst='git status'

# herdr: register running devboxes as herdr machines
[[ -x "$HOME/stripe/configs/bin/herdr-sync-machines" ]] && alias herdr-sync-machines="$HOME/stripe/configs/bin/herdr-sync-machines"

# newbox/newdata: create a box and register it with herdr (scripts in stripe/configs)
[[ -x "$HOME/stripe/configs/bin/newbox" ]] && alias newbox="$HOME/stripe/configs/bin/newbox"
[[ -x "$HOME/stripe/configs/bin/newdata" ]] && alias newdata="$HOME/stripe/configs/bin/newdata"

# swmap [project|dir] [needs|view]: print an agent swarm's stacked-PR map; `needs` = just the review queue,
# `view` = live view that redraws on change (for a side pane).
# The arg is a project name under stripe/configs/projects, a project dir, or a swarm state dir.
# No arg: the project you're cd'd into.
swmap() {
  local sub=map; [[ "${@[-1]}" == (needs|view) ]] && { sub="${@[-1]}"; set -- "${@[1,-2]}"; }
  local projects="$HOME/stripe/configs/projects" arg="${1:-$PWD}" dir state
  if [[ -d "$arg" ]]; then dir="${arg:A}"; else dir="$projects/$arg"; fi
  if [[ -r "$dir/.run/run.json" ]]; then
    state="$dir"
  else
    [[ "$dir" == "$projects"/* ]] && dir="$projects/${${dir#$projects/}%%/*}"   # inside a project → its root
    local runs=("$dir"/*/.run/run.json(N.om))                           # newest swarm first
    (( $#runs )) && state="${runs[1]%/.run/run.json}"
  fi
  if [[ -z "$state" ]]; then
    echo "swmap: no swarm state dir under ${dir}. Projects with a swarm:" >&2
    local r; for r in "$projects"/*/*/.run/run.json(N); do r="${r#$projects/}"; echo "  ${r%%/*}"; done | sort -u >&2
    return 1
  fi
  case $sub in
    map) "$HOME/.claude/skills/agent-swarm/scripts/swarm" map "$state" --print ;;
    *)   "$HOME/.claude/skills/agent-swarm/scripts/swarm" "$sub" "$state" ;;
  esac
}
(( $+functions[compdef] )) && compdef "_files -W $HOME/stripe/configs/projects -/" swmap

# autoenv
# source $(brew --prefix autoenv)/activate.sh
# AUTOENV_ENABLE_LEAVE=yes
# AUTOENV_VIEWER=cat

# context-shaver: proxy claude/codex through context-shaver (see mint pay-server/scripts/payins-foundations/context-shaver-bootstrap/README.md)
_shaver_rc=$(mint-path-resolver -repo pay-server 2>/dev/null || true)/scripts/payins-foundations/context-shaver-bootstrap/shaver-env.sh; if [ -r "$_shaver_rc" ]; then . "$_shaver_rc"; fi; unset _shaver_rc  # context-shaver
