" topo-light.vim - Matrix-style light colorscheme
" White background, dark green code, dark blue comments

highlight clear
syntax reset
let g:colors_name = "topo-light"

let s:bg      = "#ffffff"
let s:fg      = "#1a1a1a"
let s:green   = "#007700"
let s:blue    = "#0055cc"
let s:dim     = "#999999"

" --- Base ---
exec "hi Normal       guifg=".s:fg."    guibg=".s:bg
exec "hi NonText      guifg=".s:dim."   guibg=".s:bg
exec "hi EndOfBuffer  guifg=".s:bg."    guibg=".s:bg

" --- Syntax: Keywords (green) ---
exec "hi Statement    guifg=".s:green."  gui=none"
exec "hi Conditional  guifg=".s:green."  gui=none"
exec "hi Repeat       guifg=".s:green."  gui=none"
exec "hi Keyword      guifg=".s:green."  gui=none"
exec "hi Exception    guifg=".s:green."  gui=none"
exec "hi Operator     guifg=".s:green."  gui=none"
exec "hi Type         guifg=".s:green."  gui=none"
exec "hi StorageClass guifg=".s:green."  gui=none"
exec "hi PreProc      guifg=".s:green."  gui=none"
exec "hi Include      guifg=".s:green."  gui=none"
exec "hi Define       guifg=".s:green."  gui=none"

" --- Syntax: Strings, Literals, Constants (green) ---
exec "hi Constant     guifg=".s:green
exec "hi String       guifg=".s:green
exec "hi Character    guifg=".s:green
exec "hi Number       guifg=".s:green
exec "hi Boolean      guifg=".s:green
exec "hi Float        guifg=".s:green

" --- Syntax: Functions, Variables (dark) ---
exec "hi Identifier   guifg=".s:fg."    gui=none"
exec "hi Function     guifg=".s:fg
exec "hi Special      guifg=".s:fg
exec "hi Delimiter    guifg=".s:fg

" --- Comments (dark blue) ---
exec "hi Comment      guifg=".s:blue."   gui=italic"

" --- UI Elements ---
exec "hi CursorLine   guibg=#f0f0f0      cterm=none"
exec "hi CursorLineNr guifg=".s:green."  guibg=#f0f0f0"
exec "hi LineNr       guifg=#cccccc      guibg=".s:bg
exec "hi SignColumn   guibg=".s:bg
exec "hi VertSplit    guifg=#dddddd      guibg=".s:bg
exec "hi WinSeparator guifg=#dddddd      guibg=".s:bg
exec "hi StatusLine   guifg=".s:green."  guibg=#f0f0f0    gui=none"
exec "hi StatusLineNC guifg=#bbbbbb      guibg=#f0f0f0    gui=none"
exec "hi Visual       guibg=#cceecc"
exec "hi Search       guifg=#ffffff      guibg=".s:green
exec "hi IncSearch    guifg=#ffffff      guibg=".s:green
exec "hi MatchParen   guibg=#cceecc      gui=bold"
exec "hi Folded       guifg=".s:blue."   guibg=#f0f0f0"

" --- Popup / Float ---
exec "hi Pmenu        guifg=".s:fg."     guibg=#f0f0f0"
exec "hi PmenuSel     guifg=#ffffff      guibg=".s:green
exec "hi PmenuSbar    guibg=#e0e0e0"
exec "hi PmenuThumb   guibg=".s:green
exec "hi NormalFloat  guifg=".s:fg."     guibg=#f0f0f0"
exec "hi FloatBorder  guifg=".s:green."   guibg=#f0f0f0"

" --- Blink Completion Borders ---
exec "hi BlinkCmpMenuBorder          guifg=".s:green." guibg=#f0f0f0"
exec "hi BlinkCmpDocBorder           guifg=".s:green." guibg=#f0f0f0"
exec "hi BlinkCmpSignatureHelpBorder guifg=".s:green." guibg=#f0f0f0"

" --- Diagnostics ---
exec "hi DiagnosticError guifg=#cc0000"
exec "hi DiagnosticWarn  guifg=#cc7700"
exec "hi DiagnosticInfo  guifg=".s:blue
exec "hi DiagnosticHint  guifg=".s:green
exec "hi DiagnosticUnderlineError gui=undercurl guisp=#cc0000"
exec "hi DiagnosticUnderlineWarn  gui=undercurl guisp=#cc7700"

" --- Diff ---
exec "hi DiffAdd      guibg=#ddffdd"
exec "hi DiffChange   guibg=#ddeeff"
exec "hi DiffDelete   guifg=#ffdddd      guibg=#ffeeee"
exec "hi DiffText     guibg=#bbddff"

" --- Treesitter ---
exec "hi @keyword           guifg=".s:green."  gui=none"
exec "hi @keyword.return    guifg=".s:green."  gui=none"
exec "hi @keyword.function  guifg=".s:green."  gui=none"
exec "hi @keyword.operator  guifg=".s:green."  gui=none"
exec "hi @keyword.import    guifg=".s:green."  gui=none"
exec "hi @conditional       guifg=".s:green."  gui=none"
exec "hi @repeat            guifg=".s:green."  gui=none"
exec "hi @exception         guifg=".s:green."  gui=none"
exec "hi @type              guifg=".s:green."  gui=none"
exec "hi @type.builtin      guifg=".s:green."  gui=none"

exec "hi @string            guifg=".s:green
exec "hi @number            guifg=".s:green
exec "hi @number.integer    guifg=".s:green
exec "hi @number.float      guifg=".s:green
exec "hi @boolean           guifg=".s:green
exec "hi @constant          guifg=".s:green
exec "hi @constant.builtin  guifg=".s:green

exec "hi @comment           guifg=".s:blue."   gui=italic"

exec "hi @variable          guifg=".s:fg
exec "hi @variable.builtin  guifg=".s:fg
exec "hi @function          guifg=".s:fg
exec "hi @function.builtin  guifg=".s:fg
exec "hi @function.call     guifg=".s:fg
exec "hi @method            guifg=".s:fg
exec "hi @method.call       guifg=".s:fg
exec "hi @property          guifg=".s:fg
exec "hi @field             guifg=".s:fg
exec "hi @parameter         guifg=".s:fg
exec "hi @constructor       guifg=".s:fg
exec "hi @punctuation.delimiter guifg=".s:fg
exec "hi @punctuation.bracket   guifg=".s:fg
exec "hi @operator          guifg=".s:green."  gui=none"
