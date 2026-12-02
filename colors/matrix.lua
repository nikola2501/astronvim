-- matrix — port moje Sublime teme "Cyanide - Matrix" u Neovim.
-- Boje su u lua/matrix/palette.lua, ovde je samo mapiranje Sublime scope-ova
-- na vim/treesitter/LSP grupe. Mapiranje po scope-u iz tmTheme:
--   keyword, storage, storage.type          -> green
--   string, character                       -> literal, neon plavo
--   comment                                 -> comment, neon crveno
--     (u temi je obrnuto: string zelen, comment plav)
--   constant.other.symbol, inherited-class,
--     markup.heading                        -> green (isto pravilo u temi
--                                              kao string, ali nisu literali)
--   constant.numeric, constant.language,
--     support.constant, variable.parameter  -> green
--   entity.name.function, meta.function-call-> fg_func
--   entity.name.class, support.type/class   -> fg_type
--   keyword.operator                        -> fg_op   (NE green, tema ih deli)
--   variable, entity.name.tag, attribute    -> fg

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "matrix"

local p = require("matrix.palette")
local c, ui = p.sublime, p.ui

local hl = {
  -- --- UI ---------------------------------------------------------------
  Normal       = { fg = c.fg, bg = c.bg },
  NormalNC     = { fg = c.fg, bg = c.bg },
  NormalFloat  = { fg = c.fg, bg = ui.float_bg },
  FloatBorder   = { fg = ui.separator, bg = ui.float_bg },
  FloatTitle    = { fg = c.green, bg = ui.float_bg, bold = true },
  -- caret dolazi iz .sublime-color-scheme override-a (#39FF14), ne iz
  -- tmTheme-a (#CCCCCC). caret_style je "blink", block_caret false —
  -- to je 'guicursor', ne highlight grupa, pa ovde ide samo boja.
  Cursor        = { fg = c.bg, bg = c.caret },
  lCursor       = { fg = c.bg, bg = c.caret },
  TermCursor    = { fg = c.bg, bg = c.caret },
  CursorLine    = { bg = ui.cursorline },
  CursorColumn  = { bg = ui.cursorline },
  ColorColumn   = { bg = ui.cursorline },
  CursorLineNr  = { fg = c.green, bold = true },
  LineNr        = { fg = ui.gutter },
  LineNrAbove   = { fg = ui.gutter },
  LineNrBelow   = { fg = ui.gutter },
  SignColumn    = { bg = c.bg },
  FoldColumn    = { fg = ui.gutter, bg = c.bg },
  Folded        = { fg = c.fg_op, bg = ui.cursorline },
  WinSeparator  = { fg = ui.separator, bg = c.bg },
  VertSplit     = { fg = ui.separator, bg = c.bg },
  Whitespace    = { fg = c.invisibles },          -- invisibles #6A6A6A
  NonText       = { fg = c.invisibles },
  SpecialKey    = { fg = c.invisibles },
  EndOfBuffer   = { fg = c.bg },
  Conceal       = { fg = c.fg_op },

  Visual        = { bg = ui.selection },          -- selection #252525, lifted
  VisualNOS     = { bg = ui.selection },
  Search        = { fg = c.bg, bg = c.fg_op },
  IncSearch     = { fg = c.bg, bg = c.green, bold = true },
  CurSearch     = { fg = c.bg, bg = c.green, bold = true },
  -- match_brackets: true + brackets_foreground #FF0000 "foreground bold".
  -- Sublime uz to podvlaci i sadrzaj para (bracket_contents_*), za sta nvim
  -- nema ekvivalent — MatchParen boji samo par pod kursorom.
  MatchParen    = { fg = c.bracket, bold = true },

  StatusLine    = { fg = c.fg, bg = ui.float_bg },
  StatusLineNC  = { fg = c.fg_op, bg = c.bg },
  WinBar        = { fg = c.fg, bg = c.bg },
  WinBarNC      = { fg = c.fg_op, bg = c.bg },
  TabLine       = { fg = c.fg_op, bg = ui.float_bg },
  TabLineFill   = { bg = c.bg },
  TabLineSel    = { fg = c.green, bg = c.bg, bold = true },

  Pmenu         = { fg = c.fg, bg = ui.float_bg },
  PmenuSel      = { fg = c.fg, bg = ui.selection, bold = true },
  PmenuSbar     = { bg = ui.cursorline },
  PmenuThumb    = { bg = c.fg_op },
  PmenuMatch    = { fg = c.green, bold = true },
  PmenuMatchSel = { fg = c.green, bg = ui.selection, bold = true },
  WildMenu      = { fg = c.bg, bg = c.green },

  Directory     = { fg = c.green },
  Title         = { fg = c.green, bold = true },
  Question      = { fg = c.green },
  MoreMsg       = { fg = c.green },
  ModeMsg       = { fg = c.fg, bold = true },
  ErrorMsg      = { fg = c.error, bold = true },
  WarningMsg    = { fg = c.warn },
  MsgArea       = { fg = c.fg },
  QuickFixLine  = { bg = ui.selection, bold = true },
  SpecialKeyMenu= { fg = c.fg_op },
  SnippetTabstop= { bg = ui.selection },

  SpellBad      = { sp = c.error, undercurl = true },
  SpellCap      = { sp = c.warn, undercurl = true },
  SpellRare     = { sp = c.blue, undercurl = true },
  SpellLocal    = { sp = c.diff_range, undercurl = true },

  -- --- Sintaksa (klasicne vim grupe) ------------------------------------
  Comment        = { fg = c.comment },            -- scope: comment
  Constant       = { fg = c.green },              -- constant.language/other
  String         = { fg = c.literal },            -- odstupanje: tema ima green
  Character      = { fg = c.literal },
  Number         = { fg = c.green },              -- constant.numeric
  Float          = { fg = c.green },
  Boolean        = { fg = c.green },              -- constant.language
  Identifier     = { fg = c.fg },                 -- scope: variable
  Function       = { fg = c.fg_func },            -- entity.name.function
  Statement      = { fg = c.green },              -- scope: keyword
  Conditional    = { fg = c.green },
  Repeat         = { fg = c.green },
  Label          = { fg = c.green },
  Operator       = { fg = c.fg_op },              -- keyword.operator (#AAA)
  Keyword        = { fg = c.green },              -- scope: keyword
  Exception      = { fg = c.green },
  PreProc        = { fg = c.green },
  Include        = { fg = c.green },
  Define         = { fg = c.green },
  Macro          = { fg = c.green },
  PreCondit      = { fg = c.green },
  Type           = { fg = c.fg_type },            -- support.type / class
  StorageClass   = { fg = c.green },              -- scope: storage
  Structure      = { fg = c.fg_type },
  Typedef        = { fg = c.fg_type },
  Special        = { fg = c.fg_func },
  SpecialChar    = { fg = c.green, bold = true },   -- constant.character (green u temi)
  Tag            = { fg = c.fg },                 -- entity.name.tag
  Delimiter      = { fg = c.fg_op },
  SpecialComment = { fg = c.comment, bold = true },
  Debug          = { fg = c.warn },
  Underlined     = { fg = c.green, underline = true },
  Ignore         = { fg = c.invisibles },
  Error          = { fg = c.error, bold = true },
  Todo           = { fg = c.bg, bg = c.green, bold = true },

  -- --- Treesitter -------------------------------------------------------
  ["@comment"]                 = { link = "Comment" },
  ["@comment.documentation"]   = { link = "Comment" },
  ["@comment.error"]           = { fg = c.error, bold = true },
  ["@comment.warning"]         = { fg = c.warn },
  ["@comment.todo"]            = { link = "Todo" },
  ["@comment.note"]            = { fg = c.comment, bold = true },

  ["@string"]                  = { fg = c.literal },
  ["@string.escape"]           = { fg = c.green, bold = true },
  ["@string.regexp"]           = { fg = c.literal },
  ["@string.special"]          = { fg = c.literal },
  ["@string.special.url"]      = { fg = c.literal, underline = true },
  ["@character"]               = { fg = c.literal },
  ["@character.special"]       = { fg = c.green, bold = true },

  ["@number"]                  = { fg = c.green },
  ["@number.float"]            = { fg = c.green },
  ["@boolean"]                 = { fg = c.green },
  ["@constant"]                = { fg = c.green },
  ["@constant.builtin"]        = { fg = c.green },
  ["@constant.macro"]          = { fg = c.green },

  -- keyword.* je green, ali keyword.operator tema drzi na #AAA
  ["@keyword"]                 = { fg = c.green },
  ["@keyword.function"]        = { fg = c.green },
  ["@keyword.return"]          = { fg = c.green },
  ["@keyword.import"]          = { fg = c.green },
  ["@keyword.repeat"]          = { fg = c.green },
  ["@keyword.conditional"]     = { fg = c.green },
  ["@keyword.exception"]       = { fg = c.green },
  ["@keyword.modifier"]        = { fg = c.green },  -- storage.type
  ["@keyword.type"]            = { fg = c.green },
  ["@keyword.coroutine"]       = { fg = c.green },
  ["@keyword.directive"]       = { fg = c.green },
  ["@keyword.operator"]        = { fg = c.fg_op },
  ["@conditional"]             = { fg = c.green },
  ["@repeat"]                  = { fg = c.green },
  ["@label"]                   = { fg = c.green },

  ["@function"]                = { fg = c.fg_func },
  ["@function.builtin"]        = { fg = c.fg_func },
  ["@function.call"]           = { fg = c.fg_func },
  ["@function.macro"]          = { fg = c.green },
  ["@function.method"]         = { fg = c.fg_func },
  ["@function.method.call"]    = { fg = c.fg_func },
  ["@constructor"]             = { fg = c.fg_type },

  ["@type"]                    = { fg = c.fg_type },
  ["@type.builtin"]            = { fg = c.fg_type },
  ["@type.definition"]         = { fg = c.fg_type },
  ["@type.qualifier"]          = { fg = c.green },  -- storage.type
  ["@attribute"]               = { fg = c.green },
  ["@module"]                  = { fg = c.fg_type },
  ["@namespace"]               = { fg = c.fg_type },

  -- variable, support.other.variable -> foreground #CCCCCC
  ["@variable"]                = { fg = c.fg },
  ["@variable.builtin"]        = { fg = c.fg, italic = true },
  ["@variable.member"]         = { fg = c.fg },
  ["@variable.parameter"]      = { fg = c.green },  -- tema: variable.parameter
  ["@property"]                = { fg = c.fg },
  ["@field"]                   = { fg = c.fg },

  ["@operator"]                = { fg = c.fg_op },
  ["@punctuation"]             = { fg = c.fg_op },
  ["@punctuation.bracket"]     = { fg = c.fg_op },
  ["@punctuation.delimiter"]   = { fg = c.fg_op },
  ["@punctuation.special"]     = { fg = c.green },

  -- entity.name.tag / entity.other.attribute-name -> foreground
  ["@tag"]                     = { fg = c.fg },
  ["@tag.builtin"]             = { fg = c.fg },
  ["@tag.attribute"]           = { fg = c.fg },
  ["@tag.delimiter"]           = { fg = c.fg_op },

  -- markup.heading -> green (isto kao u temi)
  ["@markup.heading"]          = { fg = c.green, bold = true },
  ["@markup.strong"]           = { fg = c.fg, bold = true },
  ["@markup.italic"]           = { fg = c.fg, italic = true },
  ["@markup.underline"]        = { fg = c.fg, underline = true },
  ["@markup.strikethrough"]    = { fg = c.fg_op, strikethrough = true },
  ["@markup.link"]             = { fg = c.green, underline = true },
  ["@markup.link.label"]       = { fg = c.green },
  ["@markup.link.url"]         = { fg = c.blue, underline = true },
  ["@markup.raw"]              = { fg = c.green },
  ["@markup.raw.block"]        = { fg = c.green },
  ["@markup.quote"]            = { fg = c.comment, italic = true },
  ["@markup.list"]             = { fg = c.green },
  ["@markup.list.checked"]     = { fg = c.green, bold = true },
  ["@markup.list.unchecked"]   = { fg = c.fg_op },

  ["@diff.plus"]               = { fg = c.green },
  ["@diff.minus"]              = { fg = c.diff_del },
  ["@diff.delta"]              = { fg = c.blue },

  -- --- LSP / diagnostika ------------------------------------------------
  -- sublimelinter.mark.error/warning iz teme; info/hint nemaju ekvivalent
  -- pa idu na blue (kao komentari) i fg_op (najtiša boja u temi)
  DiagnosticError = { fg = c.error, bold = true },
  DiagnosticWarn  = { fg = c.warn },
  DiagnosticInfo  = { fg = c.blue },
  DiagnosticHint  = { fg = c.fg_op },
  DiagnosticOk    = { fg = c.green },
  DiagnosticUnderlineError = { sp = c.error, undercurl = true },
  DiagnosticUnderlineWarn  = { sp = c.warn, undercurl = true },
  DiagnosticUnderlineInfo  = { sp = c.blue, undercurl = true },
  DiagnosticUnderlineHint  = { sp = c.fg_op, undercurl = true },
  DiagnosticVirtualTextError = { fg = c.error, italic = true },
  DiagnosticVirtualTextWarn  = { fg = c.warn, italic = true },
  DiagnosticVirtualTextInfo  = { fg = c.blue, italic = true },
  DiagnosticVirtualTextHint  = { fg = c.fg_op, italic = true },

  LspReferenceText  = { bg = ui.selection },
  LspReferenceRead  = { bg = ui.selection },
  LspReferenceWrite = { bg = ui.selection, bold = true },
  LspSignatureActiveParameter = { fg = c.green, bold = true },
  LspCodeLens       = { fg = c.fg_op, italic = true },
  LspInlayHint      = { fg = c.invisibles, italic = true },

  ["@lsp.type.class"]      = { link = "@type" },
  ["@lsp.type.interface"]  = { link = "@type" },
  ["@lsp.type.struct"]     = { link = "@type" },
  ["@lsp.type.enum"]       = { link = "@type" },
  ["@lsp.type.enumMember"] = { link = "@constant" },
  ["@lsp.type.function"]   = { link = "@function" },
  ["@lsp.type.method"]     = { link = "@function.method" },
  ["@lsp.type.keyword"]    = { link = "@keyword" },
  ["@lsp.type.namespace"]  = { link = "@module" },
  ["@lsp.type.parameter"]  = { link = "@variable.parameter" },
  ["@lsp.type.property"]   = { link = "@property" },
  ["@lsp.type.variable"]   = { link = "@variable" },
  ["@lsp.type.comment"]    = { link = "@comment" },

  -- --- Diff / gitsigns --------------------------------------------------
  -- tema boji SVE gitgutter markere u #00FF41; u sign kolonu to ne radi
  -- (add/change/delete se ne razlikuju), pa change/delete uzimaju temine
  -- diff boje: markup.inserted #718c00 nije upotrebljen jer je tamniji od
  -- matrix zelenog koji je i tako "dodato" u ovoj temi
  DiffAdd    = { fg = c.green, bg = p.diff_bg.add },
  DiffChange = { fg = c.blue, bg = p.diff_bg.change },
  DiffDelete = { fg = c.diff_del, bg = p.diff_bg.delete },
  DiffText   = { fg = c.fg, bg = p.diff_bg.text, bold = true },
  diffAdded    = { fg = c.green },
  diffRemoved  = { fg = c.diff_del },
  diffChanged  = { fg = c.blue },
  diffFile     = { fg = c.fg_type, bold = true },
  diffLine     = { fg = c.diff_range, italic = true },  -- meta.diff.range

  GitSignsAdd          = { fg = c.green },
  GitSignsChange       = { fg = c.blue },
  GitSignsDelete       = { fg = c.diff_del },
  GitSignsAddNr        = { fg = c.green },
  GitSignsChangeNr     = { fg = c.blue },
  GitSignsDeleteNr     = { fg = c.diff_del },
  GitSignsAddInline    = { bg = p.diff_bg.add },
  GitSignsChangeInline = { bg = p.diff_bg.change },
  GitSignsDeleteInline = { bg = p.diff_bg.delete },
  GitSignsCurrentLineBlame = { fg = c.invisibles, italic = true },

  -- --- Plugini u ovom configu ------------------------------------------
  -- fzf-lua
  FzfLuaNormal      = { fg = c.fg, bg = c.bg },
  FzfLuaBorder      = { fg = ui.separator, bg = c.bg },
  FzfLuaTitle       = { fg = c.green, bold = true },
  FzfLuaCursorLine  = { bg = ui.selection, bold = true },
  FzfLuaCursorLineNr= { fg = c.green, bold = true },
  FzfLuaFzfMatch    = { fg = c.green, bold = true },
  FzfLuaFzfPointer  = { fg = c.green },
  FzfLuaFzfCursorLine = { bg = ui.selection },
  FzfLuaFzfPrompt   = { fg = c.green, bold = true },
  FzfLuaFzfInfo     = { fg = c.fg_op },
  FzfLuaHeaderBind  = { fg = c.green },
  FzfLuaHeaderText  = { fg = c.fg_op },
  FzfLuaPathColNr   = { fg = c.fg_op },
  FzfLuaPathLineNr  = { fg = c.fg_op },
  FzfLuaBufNr       = { fg = c.green },
  FzfLuaBufName     = { fg = c.fg },
  FzfLuaBufFlagCur  = { fg = c.green },
  FzfLuaBufFlagAlt  = { fg = c.blue },
  FzfLuaTabTitle    = { fg = c.green, bold = true },
  FzfLuaLiveSym     = { fg = c.green },

  -- blink.cmp
  BlinkCmpMenu              = { fg = c.fg, bg = ui.float_bg },
  BlinkCmpMenuBorder        = { fg = ui.separator, bg = ui.float_bg },
  BlinkCmpMenuSelection     = { bg = ui.selection, bold = true },
  BlinkCmpScrollBarThumb    = { bg = c.fg_op },
  BlinkCmpScrollBarGutter   = { bg = ui.cursorline },
  BlinkCmpLabel             = { fg = c.fg },
  BlinkCmpLabelDeprecated   = { fg = c.fg_op, strikethrough = true },
  BlinkCmpLabelMatch        = { fg = c.green, bold = true },
  BlinkCmpLabelDetail       = { fg = c.fg_op },
  BlinkCmpLabelDescription  = { fg = c.fg_op },
  BlinkCmpKind              = { fg = c.green },
  BlinkCmpSource            = { fg = c.invisibles },
  BlinkCmpDoc               = { fg = c.fg, bg = ui.float_bg },
  BlinkCmpDocBorder         = { fg = ui.separator, bg = ui.float_bg },
  BlinkCmpDocSeparator      = { fg = ui.separator },
  BlinkCmpSignatureHelp     = { fg = c.fg, bg = ui.float_bg },
  BlinkCmpSignatureHelpBorder = { fg = ui.separator, bg = ui.float_bg },
  BlinkCmpSignatureHelpActiveParameter = { fg = c.green, bold = true },
  BlinkCmpGhostText         = { fg = c.invisibles, italic = true },

  -- hop.nvim — skok mora da bode oci, pa zeleno na crnom i inverzno
  HopNextKey   = { fg = c.bg, bg = c.green, bold = true },
  HopNextKey1  = { fg = c.green, bold = true },
  HopNextKey2  = { fg = c.blue, bold = true },
  HopUnmatched = { fg = ui.gutter },
  HopCursor    = { fg = c.green },

  -- nnn / undotree / lazygit float-ovi
  NnnNormal      = { fg = c.fg, bg = c.bg },
  NnnBorder      = { fg = ui.separator },
  UndotreeNode        = { fg = c.green },
  UndotreeNodeCurrent = { fg = c.green, bold = true },
  UndotreeSeq         = { fg = c.fg_op },
  UndotreeCurrent     = { fg = c.green, bold = true },
  UndotreeNext        = { fg = c.blue },
  UndotreeTimeStamp   = { fg = c.invisibles },

  -- moj cursorword (init.lua ga preracuna iz Normal-a na ColorScheme, ovo je
  -- samo fallback ako se ta grana ne izvrsi)
  CursorWord = { bg = ui.cursorline },
}

for group, opts in pairs(hl) do
  vim.api.nvim_set_hl(0, group, opts)
end

-- --- Terminal paleta ----------------------------------------------------
-- matrix logika: sve "normalno" je zeleno/sivo, crveno i zuto samo za greske
vim.g.terminal_color_0  = c.bg
vim.g.terminal_color_1  = c.diff_del
vim.g.terminal_color_2  = c.green
vim.g.terminal_color_3  = c.warn
vim.g.terminal_color_4  = c.blue
vim.g.terminal_color_5  = c.fg_type
vim.g.terminal_color_6  = c.diff_range
vim.g.terminal_color_7  = c.fg
vim.g.terminal_color_8  = c.invisibles
vim.g.terminal_color_9  = c.error
vim.g.terminal_color_10 = c.green
vim.g.terminal_color_11 = c.warn
vim.g.terminal_color_12 = c.blue
vim.g.terminal_color_13 = c.fg_func
vim.g.terminal_color_14 = c.diff_range
vim.g.terminal_color_15 = c.fg_func
