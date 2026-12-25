# --- Chung
alias v=nvim vi=nvim
alias ..='cd ..' ...='cd ../..'
alias reload='exec zsh'
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  # Icon cần Nerd Font: đặt DOTFILES_ICONS=1 trong ~/.zshenv.local để bật.
  _icons=${DOTFILES_ICONS:+--icons}
  alias l="eza -a $_icons --group-directories-first"
  alias ll="eza -la $_icons --git --group-directories-first"
  alias lt="eza --tree --level=2 $_icons"
  unset _icons
else
  alias l='ls -A' ll='ls -lAh'
fi
(( $+commands[bat] )) && alias cat='bat --paging=never --style=plain'

# --- Git
alias g=git lg=lazygit
alias gs='git status' gd='git diff' gds='git diff --staged'
alias ga='git add' gc='git commit' gco='git checkout' gsw='git switch'
alias gl='git pull' gp='git push' gpf='git push --force-with-lease'

# --- Docker
alias d=docker dc='docker compose' ld=lazydocker
alias dps='docker ps' dcu='docker compose up -d' dcd='docker compose down'
alias dcl='docker compose logs -f --tail=100'

# --- Kubernetes
if (( $+commands[kubecolor] )); then alias k=kubecolor; else alias k=kubectl; fi
alias kx=kubectx kn=kubens
alias kg='k get' kgp='k get pods' kgs='k get svc' kgn='k get nodes' kga='k get all'
alias kd='k describe' kdp='k describe pod' kl='k logs -f --tail=100'
alias kaf='k apply -f' kdiff='k diff -f'
alias kev='k get events --sort-by=.lastTimestamp'
alias ktn='k top nodes' ktp='k top pods'
alias restart-pods='kubectl rollout restart deployment'
alias h=helm

# --- IaC (cố ý không có alias nào dùng -auto-approve)
alias tf=terraform
alias tfi='terraform init' tfv='terraform validate' tff='terraform fmt -recursive'
alias tfp='terraform plan -out=tfplan' tfa='terraform apply tfplan'
alias tfw='terraform workspace'
alias tg=terragrunt
alias ap=ansible-playbook apc='ansible-playbook --check --diff'
