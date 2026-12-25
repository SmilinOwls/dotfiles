# Chạy cho mọi zsh (kể cả script) nên giữ thật ngắn.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
[[ -r ~/.zshenv.local ]] && . ~/.zshenv.local
true
