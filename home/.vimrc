" Vim tối giản; nvim dùng cấu hình riêng ở ~/.config/nvim.
syntax on
filetype plugin indent on
set number hidden ignorecase smartcase incsearch hlsearch
set expandtab tabstop=2 shiftwidth=2 autoindent
set backspace=indent,eol,start
autocmd FileType make setlocal noexpandtab
autocmd FileType python setlocal tabstop=4 shiftwidth=4
