.PHONY: help install link dry-run cloud update doctor test lint uninstall

help: ## Danh sách lệnh
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

install: ## Cài gói và tạo symlink
	./install.sh

cloud: ## Như install, thêm CLI AWS/Azure/GCP
	./install.sh --cloud

link: ## Chỉ tạo symlink
	./install.sh --link-only

dry-run: ## Xem trước, không thay đổi gì
	./install.sh --dry-run

update: ## Nâng cấp các gói trong Brewfile và công cụ mise
	brew update
	brew bundle --file=Brewfile
	mise upgrade

doctor: ## Kiểm tra công cụ còn thiếu
	./home/.local/bin/devops-doctor

test: ## Chạy thử trong HOME tạm
	./tests/smoke.sh

lint: ## shellcheck các script bash
	shellcheck install.sh uninstall.sh tests/smoke.sh home/.local/bin/devops-doctor

uninstall: ## Gỡ symlink, khôi phục file cũ
	./uninstall.sh
