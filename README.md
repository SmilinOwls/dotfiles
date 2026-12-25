# Dotfiles cho DevOps (macOS)

Một lệnh để cài công cụ và cấu hình zsh, git, tmux, Kubernetes, IaC và cloud.

## Cài đặt

Cần có [Homebrew](https://brew.sh). Đặt repo ở chỗ cố định trước khi cài, vì các file trong `$HOME` là symlink trỏ về đây.

```bash
./install.sh --dry-run
```

```bash
./install.sh
```

| Lệnh | Tác dụng |
|---|---|
| `./install.sh` | Cài gói trong `Brewfile`, tạo symlink, cài terraform và tflint qua mise |
| `./install.sh --cloud` | Như trên, thêm CLI của AWS, Azure, GCP |
| `./install.sh --link-only` | Chỉ tạo symlink |
| `./uninstall.sh` | Gỡ symlink, khôi phục file cũ (không gỡ gói) |
| `devops-doctor` | Liệt kê công cụ còn thiếu |
| `make test` | Chạy thử trong HOME tạm |

File bị thay thế được chuyển vào `~/.dotfiles-backup/<thời gian>/`. Script không đụng tới `~/.ssh`, `~/.aws`, `~/.kube` và `~/.config/nvim`.

## Cấu trúc

```
Brewfile, Brewfile.cloud   danh sách công cụ
home/                      mọi file ở đây được symlink vào $HOME
  .config/zsh/NN-*.zsh     module zsh, nạp theo thứ tự số
  .config/starship.toml    prompt
  .config/k9s, mise, git   cấu hình công cụ
  .local/bin/              script
templates/                 mẫu để chép: ssh, aws, direnv, pre-commit
```

## Cấu hình riêng của máy

Các file này không nằm trong repo:

- `~/.zshrc.local`: biến và alias riêng (mẫu ở `templates/zshrc.local.example`)
- `~/.gitconfig.local`: tên, email, credential. Lần cài đầu, `~/.gitconfig` cũ được chép nguyên vào đây.
- `~/.zshenv.local`: đặt `DOTFILES_PROMPT=p10k` nếu muốn dùng powerlevel10k thay cho starship

`git config --global ...` sẽ ghi vào repo này. Với thông tin riêng, dùng `git config --file ~/.gitconfig.local ...`.

## Lệnh hay dùng

| Lệnh | Tác dụng |
|---|---|
| `k`, `kgp`, `kl`, `kev` | kubectl, xem pod, log, event |
| `kx`, `kn` | đổi context, namespace |
| `kex [pod]`, `klog [pod]` | mở shell, xem log; bỏ trống để chọn bằng fzf |
| `ksecret <tên>` | in secret đã giải mã |
| `knet` | pod tạm có công cụ mạng |
| `tfp` rồi `tfa` | plan ra file, rồi apply đúng plan đó |
| `awsp`, `awsl`, `awsw` | chọn profile, đăng nhập SSO, xem danh tính |
| `certinfo <host>`, `port <cổng>`, `jwtd` | xem chứng chỉ TLS, ai đang nghe cổng, giải mã JWT |
| tmux: `prefix S` | gõ đồng thời trên mọi pane |

Context Kubernetes có chữ `prod` hiện nền đỏ trên prompt.

## Phiên bản theo dự án

```bash
mise use terraform@1.9
```

mise tự chuyển phiên bản khi `cd` vào thư mục và đọc được cả `.tool-versions`.

## Docker

```bash
colima start --cpu 4 --memory 8
```

Nếu `docker compose` báo không tìm thấy, thêm vào `~/.docker/config.json`:

```json
"cliPluginsExtraDirs": ["/opt/homebrew/lib/docker/cli-plugins"]
```

## Ghi chú

- conda chỉ được nạp khi gọi lần đầu và môi trường `base` không tự kích hoạt. Chạy `conda activate` khi cần.
- Mặc định không dùng icon nên chạy được với mọi font. Nếu terminal có Nerd Font, thêm `export DOTFILES_ICONS=1` vào `~/.zshenv.local` để `l`, `ll`, `lt` hiện icon.
