" Vim configuration. Install plugins with :PlugInstall.

set nocompatible
set encoding=utf-8
set number
set relativenumber
set cursorline
set showmatch
set incsearch
set hlsearch
set ignorecase
set smartcase
set backspace=indent,eol,start
set autoindent
set tabstop=2
set softtabstop=2
set shiftwidth=2
set shiftround
set expandtab
set foldmethod=indent
set foldlevel=99
set nobackup
set nowritebackup
set noswapfile
set background=dark
syntax enable
filetype plugin indent on

let mapleader = ","

if filereadable(expand('~/.vim/autoload/plug.vim'))
  call plug#begin()

  Plug 'junegunn/fzf.vim'
  Plug 'vim-airline/vim-airline'
  Plug 'vim-airline/vim-airline-themes'
  Plug 'dense-analysis/ale'
  Plug 'sheerun/vim-polyglot'
  Plug 'glench/vim-jinja2-syntax'

  call plug#end()
endif

" vim-airline remains optional until plugins are installed.
let g:airline#extensions#tabline#enabled = 1
let g:airline_powerline_fonts = 1
let g:airline_theme = 'base16_solarized'

" ALE is used for optional linting/fixing instead of the unmaintained
" Syntastic plugin and the removed Black autocmd.
let g:ale_linters_explicit = 1
let g:ale_fix_on_save = 0
let g:ale_fixers = {
      \ 'python': ['black'],
      \ 'javascript': ['prettier'],
      \ 'typescript': ['prettier'],
      \ 'json': ['prettier'],
      \}

augroup dotfiles_filetypes
  autocmd!
  autocmd FileType python setlocal tabstop=4 softtabstop=4 shiftwidth=4 textwidth=79 expandtab
  autocmd FileType javascript,html,css setlocal tabstop=2 softtabstop=2 shiftwidth=2 textwidth=79 expandtab
augroup END

nnoremap <leader>f :Files<CR>
nnoremap <leader>w :bd<CR>
nnoremap <leader>v :vsplit<CR>
nnoremap <leader>h :split<CR>
