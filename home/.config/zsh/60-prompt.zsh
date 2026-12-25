# Mặc định dùng starship. Muốn dùng powerlevel10k sẵn có, thêm vào ~/.zshenv.local:
#   DOTFILES_PROMPT=p10k
_p10k=~/.oh-my-zsh/custom/themes/powerlevel10k/powerlevel10k.zsh-theme
if [[ $DOTFILES_PROMPT == p10k && -r $_p10k ]]; then
  source $_p10k
  [[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh
elif (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{cyan}%~%f %(?.%F{green}.%F{red})❯%f '
fi
unset _p10k
