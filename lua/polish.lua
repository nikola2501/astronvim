-- Ovo se izvršava poslednje, posle celog Astro setupa: zato su moje mape i
-- komande ovde, da pobede Astrove kad se sudare.

-- UI v2 (experimental, nvim 0.12): cmdline i poruke bez hit-enter prompta
pcall(function() require("vim._core.ui2").enable() end)

require "user.keymaps"
require "user.cursorword"
require "user.build"
require "user.git"
require "user.surround"
if vim.g.neovide then require "user.neovide" end
