# Detect OS and set platform-specific paths
if [[ "$(uname)" == "Darwin" ]]; then
    export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"
    export PATH="$HOME/bin:/usr/local/bin:$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin:/usr/bin:/bin:/usr/sbin:/sbin:$HOME/.local/share/pnpm/bin"
    FPATH="$HOMEBREW_PREFIX/share/zsh/site-functions:${FPATH}"
    _P10K="$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
    _ZSH_AUTOSUGGEST="$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR="$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/highlighters"
    _ANTIDOTE="$HOMEBREW_PREFIX/opt/antidote/share/antidote/antidote.zsh"
    _ZSH_SYNTAX_HIGHLIGHT="$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
    export HOMEBREW_NO_ENV_HINTS=1
else
    export PATH="$HOME/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/opt/rocm/bin:$HOME/.local/share/pnpm/bin"
    _P10K="/usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme"
    _ZSH_AUTOSUGGEST="/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
    ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR="/usr/share/zsh/plugins/zsh-syntax-highlighting/highlighters"
    _ANTIDOTE="/usr/share/zsh-antidote/antidote.zsh"
    _ZSH_SYNTAX_HIGHLIGHT="/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

export ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# shellcheck disable=SC2296
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  # shellcheck disable=SC1090
  # shellcheck disable=SC2296
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Activate p10k theme
# shellcheck disable=SC1091
source "$_P10K"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
# shellcheck disable=SC1090
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Needed for syntax highlighting
autoload -Uz compinit
compinit

export EDITOR="micro"
export VISUAL="micro"
export PAGER="bat"

# Use bat for man pages
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# Fix for Ghostty ssh issue: https://github.com/ghostty-org/ghostty/issues/3335
export TERM="xterm-256color"

# Activate zsh-autosuggestions
# shellcheck disable=SC1091
source "$_ZSH_AUTOSUGGEST"

# Uncomment the following line to display red dots whilst waiting for completion.
export COMPLETION_WAITING_DOTS="true"

# Load plugins with antidote
# shellcheck disable=SC1091
source "$_ANTIDOTE"
antidote load "${ZDOTDIR:-$HOME}"/.zsh_plugins.txt

# Load mise (version manager for Node, Python, and more)
eval "$(mise activate zsh)"

# Load zoxide
eval "$(zoxide init zsh)"

# fzf multi mode https://github.com/junegunn/fzf.vim/issues/483#issuecomment-907779983
export FZF_DEFAULT_OPTS='--multi --no-height --extended'
# shellcheck disable=SC1090
source <(fzf --zsh)
alias fzff="fzf --style full --preview 'prettybat --force-colorization {}' --bind 'focus:transform-header:file --brief {}'"

# atuin shell integration
eval "$(atuin init zsh)"
atuin gen-completions --shell bash --out-dir $HOME

# Stop history from populating in other tabs
unsetopt inc_append_history
unsetopt share_history

# Load bash profile
[[ -e ~/.profile ]] && emulate sh -c 'source ~/.profile'

# Load machine specific .zshrc (this should be made so it wont source itself and cause infinite loop)
# shellcheck disable=SC1090
[ -f ~/.custom.zshrc ] && source ~/.custom.zshrc

# Enable inline command string replacement
autoload -Uz replace-string
zle -N replace-string
bindkey '^X^R' replace-string

######
# BEGIN: Custom aliases/commands
######

# kill process using given port
killport() {
	lsof -t -i tcp:"$1" | xargs kill -9
}

# Open editor to edit this config file
alias zshconfig="micro ~/.zshrc"

# Open editor to edit local config file
alias zshconfig_local="micro ~/.custom.zshrc"

alias git_undo_last_commit="git reset HEAD\^"
alias git_force_push_head="git push origin +HEAD"

# Delete local git branches that were once tracking a remote branch that is now deleted
# source: https://stackoverflow.com/a/56609356
alias git_prune_local_dry="git remote prune origin && LANG=en git branch --format='%(if:equals=gone)%(upstream:track,nobracket)%(then)%(refname:short)%(end)' | grep '.'"
alias git_prune_local="git remote prune origin && LANG=en git branch --format='%(if:equals=gone)%(upstream:track,nobracket)%(then)%(refname:short)%(end)' | grep '.' | xargs git branch -D"

# Set lst colors
EZA_COLORS="$(vivid generate rose-pine)"
export EZA_COLORS
# Set system `ls` to `.ls` since we will be aliasing the `ls` command
alias ".ls"='/bin/ls -G'
# Replace `ls` command with `eza` with some nice defaults set
alias ls='eza --icons --group-directories-first --git --dereference --all --hyperlink=auto'
alias lsa='ls -lah'
alias lst='ls -T --level 2'

alias cd="z"

alias doco="docker compose"

######
# END: Custom aliases/commands
######

# Make pasting faster
# https://github.com/zsh-users/zsh-syntax-highlighting/issues/295#issuecomment-214581607
# --- actually not sure if I need this but keeping here just in case ---
zstyle ':bracketed-paste-magic' active-widgets '.self-*'

# Fix syntax highlighting on paste
zle_highlight+=(paste:none)
