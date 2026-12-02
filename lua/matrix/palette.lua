-- Paleta portovana iz moje Sublime teme:
--   ~/repos/me/dotfiles/sublime/User/mytheme/Cyanide - Matrix.tmTheme
--   (Cyanide "Neon" varijanta: matrix zeleno #00FF41 + plavi komentari)
-- Ovo je jedini izvor boja — colors/matrix.lua samo mapira scope-ove na
-- highlight grupe. Ako menjam temu u Sublime-u, menjam i ovde.

local M = {}

-- 1:1 iz tmTheme <settings> i scope pravila
M.sublime = {
  bg          = "#0a0a0a", -- background
  bg_line     = "#111111", -- lineHighlight
  bg_guide    = "#141414", -- guide
  bg_sel      = "#252525", -- selection
  bg_sep      = "#222222", -- meta.separator bg
  gutter      = "#333333", -- gutterForeground
  invisibles  = "#6a6a6a", -- invisibles

  fg          = "#cccccc", -- foreground, variables, tagovi
  fg_type     = "#dddddd", -- entity.name.class, support.type
  fg_func     = "#efefef", -- entity.name.function, meta.function-call
  fg_op       = "#aaaaaa", -- keyword.operator

  green       = "#00ff41", -- keyword, storage, number, constant
  -- Neon set: sve tri boje su na sat 100% / val 100%, sto je definicija
  -- neona — jace od ovoga ne moze bez menjanja hue-a.
  --
  -- `comment` i `literal` su zamenjeni u odnosu na svaku logiku Sublime teme
  -- (tamo je comment plav, string zelen) — komentari su crveni, literali
  -- plavi. `blue` je i dalje genericki plavi lane: git change, diagnostics
  -- info, hop, markup link, terminal — to NIJE boja komentara.
  blue        = "#00bfff", -- neon azure, 9.33:1 (tema: #5b8def)
  comment     = "#ff0055", -- neon crimson, 5.08:1 — samo komentari
  -- Moje odstupanje od Sublime teme (tamo je `string` scope zelen #00FF41):
  -- string literali dele plavi hue sa `blue`. Komentari i literali su
  -- zamenjeni u odnosu na temu, vidi `comment` gore.
  literal     = "#00bfff", -- string literali: neon azure, 9.33:1

  -- iz "Cyanide - Matrix.sublime-color-scheme" (Sublime ga merge-uje preko
  -- tmTheme-a jer ima isti base name) — globals, ne scope pravila:
  caret       = "#39ff14", -- caret: neon zeleno, NE #CCCCCC iz tmTheme-a
  bracket     = "#ff0055", -- brackets_foreground (#FF0000), ostaje crven
                           -- kao u temi (sad ista boja kao komentari)

  warn        = "#ffdd00", -- sublimelinter.mark.warning (#EDBA00) neon, 14.7:1
  error       = "#ff2200", -- sublimelinter.mark.error (#DA2000) neon, 5.17:1
  diff_add    = "#718c00", -- markup.inserted.diff
  diff_del    = "#ff2200", -- markup.deleted.diff (#C82829) neon
  diff_range  = "#00d4ff", -- meta.diff.range (#3E999F) neon cyan, 11.2:1
}

-- Sublime crta gutter/guide/lineHighlight kao zasebne slojeve, u nvim-u su to
-- obican tekst na istoj pozadini — #333333 gutter je 1.5:1 na #0a0a0a i na
-- monitoru pod prirodnom svetloscu ga nema. Ovde su ta cetiri UI sloja
-- podignuta; original iz teme je u komentaru, vracanje je jedna linija.
M.ui = {
  gutter    = "#707070", -- tema: #333333 (1.5:1 -> 4.2:1)
  cursorline= "#1c1c1c", -- tema: #111111 (skoro identicno bg-u)
  selection = "#333333", -- tema: #252525
  guide     = "#2a2a2a", -- tema: #141414
  separator = "#1f7a35", -- tema nema ekvivalent (Sublime ima 1px chrome)
  float_bg  = "#121212", -- iz .sublime-theme, layer0.tint [18,18,18]
}

-- izvedene pozadine za diff/hunk prikaz (Gvdiff, PR review) — tema definise
-- samo fg za diff, a side-by-side diff bez pozadine je necitljiv
M.diff_bg = {
  add    = "#0d2a10",
  delete = "#2a0d0d",
  change = "#0d1a2a",
  text   = "#1d3a5a",
}

return M
