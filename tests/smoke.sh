#!/usr/bin/env bash
# Cài vào một HOME tạm rồi kiểm tra. Không đụng tới HOME thật, không cài gói.
# shellcheck disable=SC2016,SC2034  # biểu thức được eval trong ok()
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
ROOT="$(mktemp -d)"
T="$ROOT/home dir" # có dấu cách để bắt lỗi quoting
mkdir -p "$T"
trap 'tmux -L dotfiles-test kill-server 2>/dev/null; rm -rf "$ROOT"' EXIT
fail=0
ok() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi; }
in_home() { env -i HOME="$T" PATH="$PATH" TERM=xterm-256color LANG=en_US.UTF-8 "$@"; }
zi() { in_home zsh -lic "$1" 2>&1; }

for f in "$REPO"/*.sh "$REPO"/tests/*.sh "$REPO"/home/.local/bin/*; do ok "cú pháp bash ${f##*/}" '/bin/bash -n "$f"'; done
for f in "$REPO"/home/.z* "$REPO"/home/.config/zsh/*.zsh; do ok "cú pháp zsh ${f##*/}" 'zsh -n "$f"'; done

echo "old zshrc" >"$T/.zshrc"
printf '[user]\n\tname = Old\n\temail = old@example.com\n' >"$T/.gitconfig"

in_home "$REPO/install.sh" --dry-run --link-only >/dev/null
ok "dry-run không thay đổi gì" '[ "$(ls -A "$T" | wc -l | tr -d " ")" = 2 ] && [ ! -L "$T/.zshrc" ]'

in_home "$REPO/install.sh" --link-only >/dev/null
rc=$?
ok "install thoát mã 0" '[ "$rc" = 0 ]'
ok "zshrc là symlink" '[ "$T/.zshrc" -ef "$REPO/home/.zshrc" ]'
ok "file cũ được sao lưu" 'grep -q "old zshrc" "$T"/.dotfiles-backup/*/.zshrc'
ok "giữ danh tính git" '[ "$(in_home git config --global --includes user.email)" = old@example.com ]'
ok "alias git hoạt động" '[ "$(in_home git config --global alias.st)" = status ]'

in_home "$REPO/install.sh" --link-only >/dev/null
ok "chạy lại không tạo thêm backup" '[ "$(ls "$T/.dotfiles-backup" | wc -l | tr -d " ")" = 1 ]'

out="$(zi 'echo READY')"
ok "zsh khởi động không có cảnh báo" '[ "$out" = READY ]'
[ "$out" = READY ] || printf '%s\n' "$out" | head -20
ok "alias và hàm có mặt" 'zi "alias k tfp restart-pods && whence -w ksecret awsp jwtd" >/dev/null'
ok "jwtd giải mã" 'zi "echo eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhYmMifQ.x | jwtd" | grep -q "\"sub\": \"abc\""'
ok "lịch sử bỏ qua secret" 'zi "zshaddhistory \"export DB_PASSWORD=abc\" && echo SAVED || echo SKIPPED" | grep -q SKIPPED'
ok "lịch sử giữ lệnh thường" 'zi "zshaddhistory \"kubectl get secret foo\" && echo SAVED" | grep -q SAVED'

if command -v tmux >/dev/null; then
  tmux_out="$(in_home tmux -L dotfiles-test -f "$T/.tmux.conf" new-session -d 2>&1 && in_home tmux -L dotfiles-test source-file "$T/.tmux.conf" 2>&1)"
  ok "tmux nạp cấu hình" '[ -z "$tmux_out" ]'
  [ -z "$tmux_out" ] || echo "$tmux_out"
fi

in_home "$REPO/uninstall.sh" >/dev/null
ok "uninstall khôi phục file cũ" '[ ! -L "$T/.zshrc" ] && grep -q "old zshrc" "$T/.zshrc"'
ok "uninstall không để lại symlink" '[ -z "$(find "$T" -type l)" ]'

if [ "$fail" = 0 ]; then echo "Tất cả đều đạt."; else echo "Có kiểm tra không đạt."; fi
exit "$fail"
