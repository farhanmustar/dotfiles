" Vim FileType Config

" Indentation config for html and htmldjango
let g:html_indent_inctags = 'body,head,tbody,p'

" Prevent auto-indenting of comments
augroup commentindent
  autocmd!
  autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o
augroup END

" Let Vim jump to the last position when reopening a file
augroup cursorpos
  autocmd!
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
augroup END

" .launch filetype as xml format
augroup rosfiletype
  autocmd!
  autocmd BufRead,BufNewFile *.launch setfiletype xml
augroup END

" git filetype config
function! GitDiffFoldExpr()
  let line = getline(v:lnum)
  if line =~# '^diff --git '
    return '>1'
  " elseif line =~# '^@@ '
  "   return '>2'
  else
    return '='
  endif
endfunction

augroup gitfiletype
  autocmd!
  autocmd FileType git,diff setlocal foldmethod=expr foldexpr=GitDiffFoldExpr()
  " TODO: consider modify isfname
  autocmd FileType git nmap <buffer> gF viWogf
augroup END

" python filetype
augroup pythonfiletype
  autocmd!
  autocmd BufEnter *.py setlocal tabstop=4
  autocmd BufEnter *.py setlocal shiftwidth=4
  autocmd BufEnter *.py setlocal expandtab
  autocmd BufEnter *.py setlocal smarttab
augroup END

" gitcommit filetype
augroup gitcommitfiletype
  autocmd!
  autocmd FileType gitcommit setlocal spell
augroup END

" ejs filetype
augroup ejsfiletype
  autocmd!
  autocmd BufRead,BufNewFile *.ejs setfiletype embedded_template
augroup END

" rust filetype
augroup rustfiletype
  autocmd!
  autocmd BufEnter *.rs setlocal scrolloff=5  " TODO: who set it to 0???
  autocmd BufEnter *.rs command! -buffer RunClippy Run timeout 30s cargo clippy
  autocmd BufEnter *.rs command! -buffer RunClippyFull Run cargo clippy
augroup END

