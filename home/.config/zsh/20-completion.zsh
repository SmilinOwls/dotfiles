# Homebrew đã cài sẵn completion của kubectl, helm, gh, argocd... vào site-functions.
[[ -n $HOMEBREW_PREFIX ]] &&
  fpath=($HOMEBREW_PREFIX/share/zsh/site-functions $HOMEBREW_PREFIX/share/zsh-completions(N) $fpath)

mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit bashcompinit
() {
  local dump="$XDG_CACHE_HOME/zsh/zcompdump"
  local -a fresh=($dump(N.mh-24))
  # Quét lại toàn bộ mỗi 24 giờ, còn lại dùng cache cho nhanh.
  if (( $#fresh )); then compinit -C -d "$dump"; else compinit -i -d "$dump"; touch "$dump"; fi
}
bashcompinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'

(( $+commands[terraform] )) && complete -o nospace -C terraform terraform
(( $+commands[tofu] )) && complete -o nospace -C tofu tofu
(( $+commands[aws_completer] )) && complete -C aws_completer aws
(( $+commands[kubecolor] )) && compdef kubecolor=kubectl
[[ -r $HOMEBREW_PREFIX/etc/bash_completion.d/az ]] && source $HOMEBREW_PREFIX/etc/bash_completion.d/az
[[ -r ~/google-cloud-sdk/completion.zsh.inc ]] && source ~/google-cloud-sdk/completion.zsh.inc
[[ -r ~/.openclaw/completions/openclaw.zsh ]] && source ~/.openclaw/completions/openclaw.zsh
