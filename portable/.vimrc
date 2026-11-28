" Portable server Vim, no external plugins
set nocompatible
let mapleader = '\'
let maplocalleader = mapleader
set encoding=utf-8
set fileformats=unix,dos
set tabstop=2 shiftwidth=2 softtabstop=2 expandtab autoindent smartindent
set autoread hidden nowrap scrolloff=5 showcmd
set ignorecase smartcase hlsearch incsearch
set history=10000 undolevels=10000
set list listchars=tab:|\ ,trail:-
set foldmethod=indent foldcolumn=1 foldlevelstart=99
set wildmenu wildmode=longest:full,full
set laststatus=2
set statusline=[%n]\ %f\ %m%r%=%{&fileencoding!=''?&fileencoding:&encoding}\ [%{&fileformat}]\ %{&filetype}\ %l:%c\ %P
if exists('+mouse')
  set mouse=a
endif
if exists('+breakindent')
  set breakindent showbreak=>>
endif
let s:state = expand('~/.vim/portable')
for s:dir in ['undo','backup','swap']
  if !isdirectory(s:state.'/'.s:dir)
    silent! call mkdir(s:state.'/'.s:dir,'p',0700)
  endif
endfor
if exists('+undofile') && isdirectory(s:state.'/undo')
  let &undodir=s:state.'/undo//'
  set undofile
endif
if isdirectory(s:state.'/backup')
  let &backupdir=s:state.'/backup//'
  set backup writebackup backupcopy=yes
endif
if isdirectory(s:state.'/swap')
  let &directory=s:state.'/swap//'
endif
filetype plugin indent on
syntax enable
set background=dark
silent! colorscheme default
if &t_Co >= 256 || has('gui_running')
  highlight Normal ctermfg=223 ctermbg=235 guifg=#d4be98 guibg=#282828
  highlight Comment ctermfg=245 guifg=#928374
  highlight String ctermfg=142 guifg=#a9b665
  highlight Constant ctermfg=175 guifg=#d3869b
  highlight Statement ctermfg=167 guifg=#ea6962
  highlight Identifier ctermfg=109 guifg=#89b482
  highlight Type ctermfg=214 guifg=#d8a657
  highlight PreProc ctermfg=208 guifg=#e78a4e
  highlight Search ctermfg=235 ctermbg=214 guifg=#282828 guibg=#d8a657
  highlight Visual ctermbg=239 guibg=#504945
  highlight StatusLine ctermfg=223 ctermbg=237 guifg=#d4be98 guibg=#3c3836
  highlight Pmenu ctermfg=223 ctermbg=237 guifg=#d4be98 guibg=#3c3836
  highlight PmenuSel ctermfg=235 ctermbg=109 guifg=#282828 guibg=#89b482
endif
nnoremap <silent> <leader><leader> :nohlsearch<CR>
nnoremap <silent> S i<CR><Esc>^mwgk:silent! s/\v +$//<CR>:noh<CR>`w
nnoremap <silent> Q a<CR><Esc>^mwgk:silent! s/\v +$//<CR>:noh<CR>`w
nnoremap s "_d
nnoremap ss "_dd
nnoremap x "_x
nnoremap X "_X
nnoremap <leader>p `[v`]
xnoremap p "_dP
nnoremap <C-z> u
inoremap <C-z> <Esc>u
xnoremap <C-z> <Esc>u
nnoremap <F2> bve
nnoremap <silent> <F8> :call append(line('.'), ['',strftime('%d/%m/%y %H:%M:%S'),'',''])<Bar>normal! 4j<CR>:write<CR>
function! s:Trim() abort
  let view=winsaveview()
  keeppatterns silent! %s/\s\+$//e
  call winrestview(view)
endfunction
nnoremap <silent> <leader>t :call <SID>Trim()<CR>
cnoremap <expr> <Down> wildmenumode() ? "\<C-n>" : "\<Down>"
cnoremap <expr> <Up> wildmenumode() ? "\<C-p>" : "\<Up>"
if has('clipboard')
  cnoremap <S-Insert> <C-r>+
  inoremap <S-Insert> <C-r>*
endif
function! s:Selection() abort
  let old=getreg('v',1,1)
  let typ=getregtype('v')
  let unnamed=getreg('"',1,1)
  let ut=getregtype('"')
  normal! gv"vy
  let val=getreg('v')
  call setreg('v',old,typ)
  call setreg('"',unnamed,ut)
  return val
endfunction
function! s:Pattern(val) abort
  return '\V'.substitute(escape(a:val,'\/'),"\n",'\\n','g')
endfunction
function! s:VisualSearch() abort
  let @/=s:Pattern(s:Selection())
  set hlsearch
  normal! n
endfunction
xnoremap <silent> // :<C-u>call <SID>VisualSearch()<CR>
function! s:VisualReplace() abort
  call feedkeys(':%s/'.s:Pattern(s:Selection()).'//gci'.repeat("\<Left>",4),'n')
endfunction
xnoremap <leader><leader>r :<C-u>call <SID>VisualReplace()<CR>
function! s:BufferAt(n) abort
  let buffers=filter(range(1,bufnr('$')),'buflisted(v:val)')
  if a:n<=len(buffers)
    execute 'buffer' buffers[a:n-1]
  endif
endfunction
for s:i in range(1,9)
  execute 'nnoremap <silent> <leader>'.s:i.' :call <SID>BufferAt('.s:i.')<CR>'
endfor
nnoremap <silent> <S-Left> :bprevious<CR>
nnoremap <silent> <S-Right> :bnext<CR>
nnoremap <silent> <C-Tab> :bnext<CR>
inoremap <S-Left> <Esc>:bprevious<CR>
inoremap <S-Right> <Esc>:bnext<CR>
inoremap <C-Tab> <Esc>:bnext<CR>
nnoremap <silent> <F12> :Lexplore<CR>
set path+=**
set wildignore+=*/.git/*,*/node_modules/*
nnoremap <leader>ff :find<Space>
nnoremap <leader>fb :ls<CR>:buffer<Space>
nnoremap <leader>fh :help<Space>
nnoremap <leader>fo :browse oldfiles<CR>
nnoremap <leader>f<leader> :copen<CR>
function! s:Grep(pattern,literal,buffers) abort
  if empty(a:pattern) | return | endif
  let pat=a:literal ? s:Pattern(a:pattern) : escape(a:pattern,'/')
  let files=a:buffers ? map(filter(range(1,bufnr('$')),'buflisted(v:val) && filereadable(bufname(v:val))'),'fnameescape(bufname(v:val))') : map(filter(glob('**/*',0,1),'filereadable(v:val) && v:val !~# ''\(^\|/\)\(\.git\|node_modules\)/'''),'fnameescape(v:val)')
  if empty(files) | echo 'No files to search' | return | endif
  try
    execute 'silent vimgrep /'.pat.'/gj '.join(files)
    let @/=pat
    set hlsearch
    copen
  catch /^Vim/
    echo v:exception
  endtry
endfunction
nnoremap <leader>fg :call <SID>Grep(input('Grep (Vim regex): '),0,0)<CR>
nnoremap <leader>fs :call <SID>Grep(expand('<cword>'),1,0)<CR>
xnoremap <leader>fs :<C-u>call <SID>Grep(<SID>Selection(),1,0)<CR>
nnoremap <leader>fS :call <SID>Grep(expand('<cword>'),1,1)<CR>
nnoremap <leader>f/ :call <SID>Grep(input('Grep open files: '),0,1)<CR>
function! s:Comment(first,last) abort
  let parts=split(&commentstring,'%s',1)
  if len(parts)!=2 || empty(parts[0]) | return | endif
  let pre=parts[0]
  let post=parts[1]
  let all=1
  for n in range(a:first,min([a:last,line('$')]))
    let body=substitute(getline(n),'^\s*','','')
    if !empty(body) && !(stridx(body,pre)==0 && (empty(post) || strpart(body,strlen(body)-strlen(post))==#post))
      let all=0
    endif
  endfor
  for n in range(a:first,min([a:last,line('$')]))
    let line=getline(n)
    let indent=matchstr(line,'^\s*')
    let body=strpart(line,strlen(indent))
    if empty(body) | continue | endif
    if all
      call setline(n,indent.strpart(body,strlen(pre),strlen(body)-strlen(pre)-strlen(post)))
    else
      call setline(n,indent.pre.body.post)
    endif
  endfor
endfunction
function! PortableCommentOperator(type) abort
  call s:Comment(line("'["),line("']"))
endfunction
nnoremap <silent> gcc :<C-u>call <SID>Comment(line('.'),line('.')+v:count1-1)<CR>
nnoremap gc :set operatorfunc=PortableCommentOperator<CR>g@
xnoremap <silent> gc :<C-u>call <SID>Comment(line("'<"),line("'>"))<CR>
augroup portable_vim
  autocmd!
  autocmd BufReadPost * if &buftype == '' && line("'\"") > 0 && line("'\"") <= line('$') | call cursor(line("'\""),col("'\"")) | endif
  autocmd FocusGained,BufEnter,CursorHold * if &buftype == '' | silent! checktime | endif
  autocmd BufRead,BufNewFile *.xsl setlocal filetype=xml
  autocmd BufRead,BufNewFile *.jsp setlocal filetype=java
  autocmd BufRead,BufNewFile index.jsp,dataHelper.jsp setlocal filetype=jsp
augroup END
