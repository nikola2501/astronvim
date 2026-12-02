" Vim compiler file
" Compiler: Odin
" Vim ships ~130 compiler files but not one for odin. This is that file.
" Manually: :compiler odin

if exists('current_compiler')
  finish
endif
let current_compiler = 'odin'

let s:save_cpo = &cpo
set cpo-=C

CompilerSet makeprg=odin\ build\ .

" odin reports: path(line:column) Error: message
" The prefix is not always "Error:" — there is "Syntax Error:" too. So the
" typed patterns (E/W) come first, then a GENERIC one catching any prefix:
" anything carrying (line:column) has to be jumpable. %-G%.%# drops the rest
" (the echoed source line and the caret).
CompilerSet errorformat=%f(%l:%c)\ Syntax\ %trror:\ %m,%f(%l:%c)\ %trror:\ %m,%f(%l:%c)\ %tarning:\ %m,%f(%l:%c)\ %m,%-G%.%#

let &cpo = s:save_cpo
unlet s:save_cpo
