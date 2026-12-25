# Nạp các module trong ~/.config/zsh theo thứ tự số.
# Cấu hình riêng của máy (không commit): ~/.zshrc.local
for _f in "$XDG_CONFIG_HOME"/zsh/<->-*.zsh(N); do source "$_f"; done
unset _f
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
# Phải nạp sau cùng.
_source_plugin zsh-syntax-highlighting
true
