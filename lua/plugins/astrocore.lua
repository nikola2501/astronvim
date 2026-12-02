-- AstroCore: opcije i Astro mape koje se gase. Moje mape žive u lua/user/
-- (polish.lua ih učitava poslednje, pa pobeđuju Astrove kad se sudare).

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    features = {
      large_buf = { size = 1024 * 256, lines = 10000 },
      autopairs = true,
      cmp = true,
      diagnostics = { virtual_text = true, virtual_lines = false },
      highlighturl = true,
      notifications = true,
    },
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    options = {
      opt = {
        number = true,
        relativenumber = true,
        tabstop = 4,
        shiftwidth = 4,
        expandtab = true,
        mouse = "a",
        updatetime = 250,
        cursorline = true,
        hlsearch = true,
        ignorecase = true,
        smartcase = true,
        clipboard = "unnamedplus",
        -- undo koji preživi zatvaranje fajla; nvim ga drži u state dir-u
        undofile = true,
        scrolloff = 4,
        -- novi prozori desno i dole, gde oko već gleda
        splitright = true,
        splitbelow = true,
        signcolumn = "yes",
        spell = false,
        wrap = false,
      },
    },
    mappings = {
      n = {
        -- <Leader>x je moj surround-delete (lua/user/surround.lua). Astrova
        -- x grupa ima samo ove dve, a :copen / :lopen ih ionako pokrivaju.
        ["<Leader>x"] = false,
        ["<Leader>xq"] = false,
        ["<Leader>xl"] = false,
      },
    },
  },
}
