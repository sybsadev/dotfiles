" gVim on Windows
let mapleader = " "
let maplocalleader = ","

source $VIMRUNTIME/vimrc_example.vim
filetype plugin indent on
syntax enable

" Uncomment to use a built-in color scheme.
" colorscheme habamax

set number
set relativenumber
set cursorline
set ignorecase
set smartcase

call mkdir(expand('~/vim-undo'), 'p')
set undodir=~/vim-undo
set undofile

nnoremap <leader>w <Cmd>write<CR>

" Accept the selected completion, or select and accept the first item.
function! s:GoCompletionTab() abort
  if !pumvisible()
    return "\<Tab>"
  endif
  if complete_info(['selected']).selected < 0
    return "\<C-n>\<C-y>"
  endif
  return "\<C-y>"
endfunction

" Go LSP. Use PATH first, then the default Go tools directory.
let s:gopls = exepath('gopls')
if empty(s:gopls)
  let s:gopls = expand('$USERPROFILE/go/bin/gopls.exe')
endif

if has('vim9script') && executable(s:gopls)
      \ && !empty(globpath(&packpath, 'pack/*/opt/lsp', 0, 1))
  packadd lsp
  call LspAddServer([{
        \ 'name': 'gopls',
        \ 'filetype': ['go', 'gomod'],
        \ 'path': s:gopls,
        \ 'args': ['serve']
        \ }])
  call LspOptionsSet({'autoComplete': v:true, 'highlightDiagInline': v:true, 'showDiagWithSign': v:true})

  augroup go_lsp_keys
    autocmd!
    autocmd FileType go inoremap <buffer> <expr> <Tab> <SID>GoCompletionTab()
    autocmd FileType go nnoremap <buffer> K <Cmd>LspHover<CR>
    autocmd FileType go nnoremap <buffer> gd <Cmd>belowright LspGotoDefinition<CR>
    autocmd FileType go nnoremap <buffer> ]d <Cmd>LspDiag next<CR>
    autocmd FileType go nnoremap <buffer> [d <Cmd>LspDiag prev<CR>
    autocmd FileType go nnoremap <buffer> <leader>e <Cmd>LspDiag current<CR>
    autocmd FileType go nnoremap <buffer> <leader>d <Cmd>LspDiag show<CR>
    autocmd FileType go nnoremap <buffer> <leader>f <Cmd>LspFormat<CR>
  augroup END
endif
