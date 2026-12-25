[[ -z $HOMEBREW_PREFIX && -r ~/.zprofile ]] && source ~/.zprofile

export EDITOR=nvim VISUAL=nvim
(( $+commands[nvim] )) || export EDITOR=vim VISUAL=vim
export LESS=-FRX
export K9S_CONFIG_DIR="$XDG_CONFIG_HOME/k9s"
export BAT_THEME=ansi

typeset -U path fpath   # tự bỏ mục trùng
path=(~/.local/bin ~/bin(N) ~/.krew/bin(N) $path)

# --- SDK, chỉ bật khi có trên máy
[[ -r ~/google-cloud-sdk/path.zsh.inc ]] && source ~/google-cloud-sdk/path.zsh.inc

if [[ -x ~/miniforge3/bin/conda ]]; then
  # Hook của conda chậm, nên chỉ nạp khi gọi conda/mamba lần đầu.
  # Thư mục bin đặt cuối PATH để không che công cụ của Homebrew.
  path+=(~/miniforge3/bin)
  _load_conda() {
    unfunction conda mamba _load_conda
    eval "$(~/miniforge3/bin/conda shell.zsh hook)"
    [[ -r ~/miniforge3/etc/profile.d/mamba.sh ]] && source ~/miniforge3/etc/profile.d/mamba.sh
  }
  conda() { _load_conda; conda "$@"; }
  mamba() { _load_conda; mamba "$@"; }
fi

# --- Lịch sử lệnh
HISTFILE=~/.zsh_history HISTSIZE=100000 SAVEHIST=100000
setopt extended_history share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks
# Không lưu các lệnh gán secret trực tiếp. Lệnh bắt đầu bằng dấu cách cũng không được lưu.
zshaddhistory() {
  emulate -L zsh -o extended_glob
  [[ $1 != (#i)*(secret|token|password|passwd|access_key)[a-z_]#=[^[:space:]]* ]]
}

setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments no_beep
bindkey -e
