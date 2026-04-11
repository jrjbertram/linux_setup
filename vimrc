"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => General
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" based off someone's example vimrc, though I can't remember 
" whose.  customized from there.

" -- Leader --
let mapleader = " "


" -- UI / Editing --
set mouse=a
set number
set foldenable
set showmode
set tabstop=3
set shiftwidth=3
set expandtab
set smarttab
set smartindent
set virtualedit=all
set laststatus=2
let $LANG='en'
set langmenu=en
set hlsearch
set incsearch
set ai "Auto indent
set si "Smart indent
set wrap "Wrap lines


" Sets how many lines of history VIM has to remember
set history=10000


set mousemodel=popup


" Return to last position in a file
augroup remember_cursor_position
    autocmd!
    autocmd BufReadPost *
        \ if line( "'\"" ) && line( "'\"" ) <= line("$") |
        \   execute "normal! g`\"" |
        \ endif
augroup END

tnoremap <PageUp> <C-w>N

set nofsync


" -- Mappings

" Switch windows using CTRL and normal vim directions
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-h> <C-w>h    # ctrl-H is backspace in shell though, so may not work
nnoremap <C-l> <C-w>l

" Switch windows using leader and vim directions
nnoremap <leader>j <C-w>j
nnoremap <leader>k <C-w>k
nnoremap <leader>h <C-w>h
nnoremap <leader>l <C-w>l

" Quick navigation to windows
nnoremap <leader>1 <C-w>1w   
nnoremap <leader>2 <C-w>2w   
nnoremap <leader>3 <C-w>3w   
nnoremap <leader>4 <C-w>4w   
nnoremap <leader>5 <C-w>5w   
nnoremap <leader>6 <C-w>6w   
nnoremap <leader>7 <C-w>7w   
nnoremap <leader>8 <C-w>8w   
nnoremap <leader>9 <C-w>9w   

" Keepcurrent file; open its dir in splits
nnoremap <F2> :vsplit %:h<CR>
nnoremap <F3> :split %:h<CR>

" Open current file's directory (keeps file)
nnoremap <F4> :edit %:h<CR>

" Reload the current file
nnoremap <F5> :e %<CR>

" Reload vimrc file
nnoremap <F9> :source $MYVIMRC<CR>

" Resize splits with Alt+Arrows 
nnoremap <silent> <A-Down>   :resize -2<CR>
nnoremap <silent> <A-Up>     :resize +2<CR>
nnoremap <silent> <A-Left>   :vertical resize -2<CR>
nnoremap <silent> <A-Right>  :vertical resize +2<CR>

" Also works in terminals!
tnoremap <silent> <A-Down>   <C-w>:resize -2<CR>
tnoremap <silent> <A-Up>     <C-w>:resize +2<CR>
tnoremap <silent> <A-Left>   <C-w>:vertical resize -2<CR>
tnoremap <silent> <A-Right>  <C-w>:vertical resize +2<CR>

" Launch terminals from documents
nnoremap vt :vert term<CR>
nnoremap ht :term<CR>

" Set to auto read when a file is changed from the outside
set autoread
au FocusGained,BufEnter * silent! checktime

" Fast saving
nmap <leader>w :w!<cr>


" Grepping
" Search recursively for WORD under cursor in all **/*.txt and open the quickfix
nnoremap <leader>p :vimgrep /\<<C-r><C-w>\>/gj **/*.txt<CR>:copen

" Same but onto the location list for the current window
nnoremap <leader>l :lvimgrep /\<<C-r><C-w>\>/gj **/*.txt<CR>:copen

" Diff helpers: put current hunk and advance to next
nnoremap dp :diffput<CR>]c

" Diff options
set diffopt=internal,filler,iwhiteall,closeoff,algorithm:minimal

" Status line
set statusline=[%{bufwinnr(bufnr())}]\ %<%f\ %h%m%r%=%-14.(%l,%c%v%)\ \ %P

filetype plugin indent on

" Handy short cuts
nnoremap Vimrc :split ~/.vimrc<CR>

" Plugins
call plug#begin()

" A warning popup window
function! Warn( msg )
    let nr = winnr()
    let width=winwidth(nr)
    let height=winheight(nr) 
    let [ row, col ]= win_screenpos( nr )

    call popup_create( a:msg,
        \ {
            \ 'pos': 'center',
            \ 'time': 1500,
            \ 'border'': [],
            \ 'padding': [ 2, 2, 2, 2 ],
            \ 'filter': 'popup_filter_menu',
            \ 'mapping': 0,
            \ 'highlight': 'StatusLine',
            \
            \ } )

endfunction

" This causes the border to flash for a bit to draw the eye to the
" window that is getting the focus.
function! FocusNotification() 
    let nr = winnr()
    let width=winwidth(nr)
    let height=winheight(nr) 
    let [ row, col ]= win_screenpos( nr )

    call popup_create( '',
        \ {
            \ 'line': row,
            \ 'col': col,
            \ 'time': 700,
            \ 'minheight': height,
            \ 'minwidth': width,
            \ 'mask': [ [ 2, -2, 2, -2 ] ],
            \ 'highlight': 'Visual'
            \ } )
            
endfunction


augroup WindowFocusChange
    autocmd!
    autocmd WinEnter * 
                \ execute ": call FocusNotification()"
augroup END

" Enable filetype plugins
filetype plugin on
filetype indent on


" I don't remember why I did this
source $VIMRUNTIME/delmenu.vim
source $VIMRUNTIME/menu.vim


" Always show current position
set ruler

" Height of the command bar
set cmdheight=1

" A buffer becomes hidden when it is abandoned
set hid

" Configure backspace so it acts as it should act
set backspace=eol,start,indent
set whichwrap+=<,>,h,l

" Ignore case when searching
set ignorecase

" When searching try to be smart about cases
set smartcase

" Don't redraw while executing macros (good performance config)
set lazyredraw

" For regular expressions turn magic on
set magic

" Show matching brackets when text indicator is over them
set showmatch

" How many tenths of a second to blink when matching brackets
set mat=2

" No annoying sound on errors
set noerrorbells
set novisualbell
set t_vb=
set tm=500

" Add a bit extra margin to the left
set foldcolumn=1

" Set regular expression engine to auto
set regexpengine=0

" Set utf8 as standard encoding and en_US as the standard language
set encoding=utf8

" Use Unix as the standard file type
set ffs=unix,dos,mac


"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Colors and Fonts
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Enable syntax highlighting
syntax enable

" Enable 256 colors palette in Gnome Terminal
if $COLORTERM == 'gnome-terminal'
    set t_Co=256
endif


" Set extra options when running in GUI mode
if has("gui_running")
    set guioptions-=T
    set guioptions-=e
    set t_Co=256
    set guitablabel=%M\ %t
endif

set background=dark
colorscheme codedark


"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Files, backups and undo
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Turn backup off, since most stuff is in SVN, git etc. anyway...
set nobackup
set nowb
set noswapfile


"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Text, tab and indent related
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Linebreak after a certain width
set lbr
set tw=120


"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Moving around, tabs, windows and buffers
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

" Useful mappings for managing tabs
map <leader>tn :tabnew<cr>
map <leader>to :tabonly<cr>
map <leader>tc :tabclose<cr>
map <leader>tm :tabmove
map <leader>t<leader> :tabnext<cr>

" Let 'tl' toggle between this and the last accessed tab
let g:lasttab = 1
nmap <leader>tl :exe "tabn ".g:lasttab<CR>
au TabLeave * let g:lasttab = tabpagenr()


" Opens a new tab with the current buffer's path
" Super useful when editing files in the same directory
map <leader>te :tabedit <C-r>=escape(expand("%:p:h"), " ")<cr>/

" Switch CWD to the directory of the open buffer
map <leader>cd :cd %:p:h<cr>:pwd<cr>

" Specify the behavior when switching between buffers
try
  set switchbuf=useopen,usetab,newtab
  set stal=2
catch
endtry

""""""""""""""""""""""""""""""
" => Status line
""""""""""""""""""""""""""""""
" Always show the status line
set laststatus=2

" Format the status line
set statusline=\%F%m%r%h\ %w\ \ CWD:\ %r%{getcwd()}%h\ \ \ Line:\ %l\ \ Column:\ %c



"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" => Misc
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Remove the Windows ^M - when the encodings gets messed up
noremap <Leader>m mmHmt:%s/<C-V><cr>//ge<cr>'tzt'm

" Toggle paste mode on and off
map <leader>pp :setlocal paste!<cr>



set number
set belloff=all


" Fix diff output so it uses red and green.
set termguicolors

augroup RedGreenDiff
  autocmd!
  autocmd ColorScheme,VimEnter * call s:RedGreenDiff()
augroup END

function! s:RedGreenDiff() abort
  highlight DiffAdd    gui=bold guibg=#1f6f3a guifg=NONE
  highlight DiffChange gui=NONE guibg=#2a6f2a guifg=NONE
  highlight DiffDelete gui=bold guibg=#7a1e1e guifg=NONE
  highlight DiffText   gui=bold guibg=#a12b2b guifg=NONE
  highlight DiffFill   gui=NONE guibg=#2b2b2b guifg=NONE
endfunction

