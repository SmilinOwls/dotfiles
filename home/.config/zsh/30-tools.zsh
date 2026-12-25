# Nạp plugin từ Homebrew, nếu không có thì lấy từ oh-my-zsh.
_source_plugin() {
  local f
  for f in "$HOMEBREW_PREFIX/share/$1/$1.zsh" ~/.oh-my-zsh/custom/plugins/$1/$1.zsh; do
    [[ -r $f ]] && { source "$f"; return; }
  done
}

(( $+commands[mise] )) && eval "$(mise activate zsh)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[rbenv] )) && eval "$(rbenv init - zsh)"

if (( $+commands[fzf] )); then
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border'
  (( $+commands[fd] )) && export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  source <(fzf --zsh)
fi

_source_plugin zsh-autosuggestions
