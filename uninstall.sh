#!/usr/bin/env bash
# Gỡ symlink của repo này và khôi phục bản sao lưu gần nhất. Không gỡ gói Homebrew.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

while IFS= read -r -d '' src; do
  rel="${src#"$REPO"/home/}"
  dest="$HOME/$rel"
  if [ ! -L "$dest" ] || [ "$(readlink "$dest")" != "$src" ]; then continue; fi
  rm "$dest"
  latest=""
  # Tên thư mục là timestamp nên glob đã sắp theo thời gian; lấy cái cuối.
  for dir in "$HOME"/.dotfiles-backup/*/; do
    if [ -e "$dir$rel" ] || [ -L "$dir$rel" ]; then latest="$dir$rel"; fi
  done
  if [ -n "$latest" ]; then
    mv "$latest" "$dest"
    echo "khôi phục ~/$rel"
  else
    echo "gỡ ~/$rel"
  fi
done < <(find "$REPO/home" -type f ! -name .DS_Store -print0)

echo "Xong. ~/.gitconfig.local và ~/.zshrc.local được giữ nguyên."
