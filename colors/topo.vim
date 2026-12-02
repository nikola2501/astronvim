" topo.vim - Matrix-style colorscheme
" Black background, bright green code, blue comments

highlight clear
syntax reset
let g:colors_name = "topo"

let s:bg      = "#000000"
let s:fg      = "#f0f0f0"
let s:green   = "#00ff00"
let s:blue    = "#00aaff"
let s:dim     = "#888888"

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

" --- Syntax: Functions, Variables (white) ---
exec "hi Identifier   guifg=".s:fg."    gui=none"
exec "hi Function     guifg=".s:fg
exec "hi Special      guifg=".s:fg
exec "hi Delimiter    guifg=".s:fg

" --- Comments (bright blue) ---
exec "hi Comment      guifg=".s:blue."   gui=italic"

" --- UI Elements ---
exec "hi CursorLine   guibg=#0a0a0a      cterm=none"
exec "hi CursorLineNr guifg=".s:green."  guibg=#0a0a0a"
exec "hi LineNr       guifg=#333333      guibg=".s:bg
exec "hi SignColumn   guibg=".s:bg
exec "hi VertSplit    guifg=#222222      guibg=".s:bg
exec "hi WinSeparator guifg=#222222      guibg=".s:bg
exec "hi StatusLine   guifg=".s:green."  guibg=#0a0a0a    gui=none"
exec "hi StatusLineNC guifg=#444444      guibg=#0a0a0a    gui=none"
exec "hi Visual       guibg=#003300"
exec "hi Search       guifg=#000000      guibg=".s:green
exec "hi IncSearch    guifg=#000000      guibg=".s:green
exec "hi MatchParen   guibg=#003300      gui=bold"
exec "hi Folded       guifg=".s:blue."   guibg=#0a0a0a"

" --- Popup / Float ---
exec "hi Pmenu        guifg=".s:fg."     guibg=#0a0a0a"
exec "hi PmenuSel     guifg=#000000      guibg=".s:green
exec "hi PmenuSbar    guibg=#111111"
exec "hi PmenuThumb   guibg=".s:green
exec "hi NormalFloat  guifg=".s:fg."     guibg=#0a0a0a"
exec "hi FloatBorder  guifg=".s:green."   guibg=#0a0a0a"

" --- Blink Completion Borders ---
exec "hi BlinkCmpMenuBorder          guifg=".s:green." guibg=#0a0a0a"
exec "hi BlinkCmpDocBorder           guifg=".s:green." guibg=#0a0a0a"
exec "hi BlinkCmpSignatureHelpBorder guifg=".s:green." guibg=#0a0a0a"

" --- Diagnostics ---
exec "hi DiagnosticError guifg=#ff0000"
exec "hi DiagnosticWarn  guifg=#ffaa00"
exec "hi DiagnosticInfo  guifg=".s:blue
exec "hi DiagnosticHint  guifg=".s:green
exec "hi DiagnosticUnderlineError gui=undercurl guisp=#ff0000"
exec "hi DiagnosticUnderlineWarn  gui=undercurl guisp=#ffaa00"

" --- Diff ---
exec "hi DiffAdd      guibg=#002200"
exec "hi DiffChange   guibg=#001a33"
exec "hi DiffDelete   guifg=#550000      guibg=#110000"
exec "hi DiffText     guibg=#003366"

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
