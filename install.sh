#!/usr/bin/env bash
# Cài dotfiles. Tương thích bash 3.2 có sẵn trên macOS.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-$$"
DRY=0 PACKAGES=1 CLOUD=0

usage() {
  cat <<'U'
Cách dùng: ./install.sh [tuỳ chọn]
  --dry-run     chỉ in ra những gì sẽ làm, không thay đổi gì
  --link-only   chỉ tạo symlink, không cài gói
  --cloud       cài thêm CLI của AWS, Azure, GCP (Brewfile.cloud)
  -h, --help    trợ giúp
U
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --link-only) PACKAGES=0 ;;
    --cloud) CLOUD=1 ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Tuỳ chọn không hợp lệ: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if [ "$CLOUD" = 1 ] && [ "$PACKAGES" = 0 ]; then
  echo "--cloud và --link-only không dùng chung được." >&2
  exit 2
fi

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
run() {
  if [ "$DRY" = 1 ]; then printf '  [dry-run] %s\n' "$*"; else "$@"; fi
}

install_packages() {
  if ! command -v brew >/dev/null; then
    [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
    [ -x /usr/local/bin/brew ] && eval "$(/usr/local/bin/brew shellenv)"
  fi
  if ! command -v brew >/dev/null; then
    echo "Chưa có Homebrew. Cài theo https://brew.sh rồi chạy lại." >&2
    exit 1
  fi
  info "Cài gói từ Brewfile (không nâng cấp gói đã có)"
  run brew bundle --no-upgrade --file="$REPO/Brewfile"
  if [ "$CLOUD" = 1 ]; then
    info "Cài CLI cloud"
    run brew bundle --no-upgrade --file="$REPO/Brewfile.cloud"
  fi
}

# Giữ lại toàn bộ gitconfig cũ (danh tính, credential...) trong ~/.gitconfig.local.
# File này được include cuối cùng nên giá trị cũ của bạn luôn thắng.
keep_git_identity() {
  local old="$HOME/.gitconfig" new="$HOME/.gitconfig.local"
  [ -e "$new" ] && return 0
  [ -e "$old" ] || return 0
  [ "$old" -ef "$REPO/home/.gitconfig" ] && return 0
  info "Giữ cấu hình git cũ trong ~/.gitconfig.local"
  run cp "$old" "$new"
  run chmod 600 "$new"
}

link_files() {
  local src rel dest
  info "Tạo symlink"
  while IFS= read -r -d '' src; do
    rel="${src#"$REPO"/home/}"
    dest="$HOME/$rel"
    [ "$dest" -ef "$src" ] && continue
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      echo "  sao lưu ~/$rel"
      run mkdir -p "$BACKUP/$(dirname "$rel")"
      run mv "$dest" "$BACKUP/$rel"
    fi
    run mkdir -p "$(dirname "$dest")"
    run ln -s "$src" "$dest"
    echo "  ~/$rel"
  done < <(find "$REPO/home" -type f ! -name .DS_Store -print0)
}

[ "$PACKAGES" = 1 ] && install_packages
keep_git_identity
link_files
run mkdir -p "$HOME/.terraform.d/plugin-cache"

if [ "$PACKAGES" = 1 ]; then
  info "Cài công cụ do mise quản lý (terraform, tflint)"
  # Chạy từ $HOME để không đọc nhầm cấu hình mise của thư mục hiện tại.
  if [ "$DRY" = 1 ]; then echo "  [dry-run] mise install"; else (cd "$HOME" && mise install); fi
fi

[ -d "$BACKUP" ] && info "File cũ đã được sao lưu ở $BACKUP"
info "Xong. Mở terminal mới (hoặc: exec zsh), rồi chạy: devops-doctor"
