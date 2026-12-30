# history
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify share_history hist_fcntl_lock

# options
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus
setopt always_to_end complete_in_word interactive_comments long_list_jobs
unsetopt flow_control
WORDCHARS=''

# key bindings
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[OH' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[OF' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# quote special characters in pasted URLs
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic

# colors
eval "$(dircolors -b)"
export LESS=-R
alias ls='ls --color=tty'
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'

# completion
mkdir -p ~/.cache/zsh
autoload -Uz compinit
compinit -d ~/.cache/zsh/zcompdump
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path ~/.cache/zsh
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USERNAME -o pid,user,comm -w -w'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

# plugins, fzf-tab must load after compinit and before autosuggestions and fzf
source ~/.zsh/plugins/fzf-tab/fzf-tab.plugin.zsh
source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# fzf
export PATH="$HOME/.fzf/bin:$PATH"
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_CTRL_T_OPTS="--preview 'batcat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_COMMAND='fdfind --type d --hidden --exclude .git'

# zoxide
eval "$(zoxide init zsh)"

# local binaries (uv, starship, nvim)
export PATH="$HOME/.local/bin:$PATH"

# fnm
FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# go
export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"

# nvim
alias nv=nvim

# terminal title
autoload -Uz add-zsh-hook
__title_precmd() { print -Pn '\e]0;%15<..<%~%<<\a' }
__title_preexec() { printf '\e]0;%s\a' "${1%%[[:space:]]*}" }
add-zsh-hook precmd __title_precmd
add-zsh-hook preexec __title_preexec

# rex
if [[ -n $REX_BLOCK ]]; then
    __pwd_file=~/.cache/rex_pwd/$REX_BLOCK
    mkdir -p ~/.cache/rex_pwd
    find ~/.cache/rex_pwd -type f -mtime +30 ! -name "$REX_BLOCK" -delete
    if [[ $PWD == "$HOME" || $PWD =~ '^/mnt/c/Users(/[^/]+)?$' ]] && [[ -s $__pwd_file ]]; then
        cd "$(<"$__pwd_file")"
    fi
fi
__on_prompt() {
    [[ -n $REX_BLOCK ]] && printf '%s\n' "$PWD" > "$__pwd_file"
    printf '\e]7;file://%s%s\e\\' "$HOST" "$PWD"
}
add-zsh-hook precmd __on_prompt

# must stay last
source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
eval "$(starship init zsh)"
