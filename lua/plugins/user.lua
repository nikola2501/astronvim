-- Pluginovi iz mog starog vim.pack configa (MY_nvim) koje Astro nema, i
-- moja podešavanja za one koje ima (blink, gitsigns). LazyGit ide kroz
-- Astrov snacks.lazygit, autopairs kroz nvim-autopairs, bufferline kroz
-- Astrov heirline tabline — ti pluginovi se ne dupliraju.

---@type LazySpec
return {
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    init = function()
      -- fzf-lua pravi svoj RPC server pri setup-u sa imenom
      -- "fzf-lua.<timestamp>", a unix socket na macOS-u staje u 104 bajta.
      -- stdpath("run") je ovde već 78 znakova, i nvim na ime još zakači
      -- ".<pid>.<n>", pa serverstart pukne sa "invalid argument". Ova
      -- instanca već ima server, pa ga reuse-ujemo.
      if not vim.g.fzf_lua_server then
        vim.g.fzf_lua_server = vim.v.servername ~= "" and vim.v.servername or vim.fn.serverstart "fzf-lua"
      end
    end,
    opts = {
      -- svi pickeri fullscreen, preview sakriven (F4 ga pali, F2 fullscreen)
      winopts = { fullscreen = true, preview = { hidden = true } },
      -- LSP pickeri po defaultu idu sync sa 5s timeoutom i zamrznu editor
      -- dok server ne odgovori. Async otvara picker odmah.
      lsp = {
        async_or_timeout = true,
        code_actions = { async_or_timeout = true },
        finder = { async_or_timeout = true },
      },
    },
  },

  {
    "smoka7/hop.nvim",
    version = "2.*",
    cmd = { "HopWord", "HopLine", "HopChar1", "HopChar2", "HopPattern" },
    opts = { keys = "etovxqpdygfblzhckisuran" },
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    lazy = true,
    config = function() require("harpoon").setup() end,
  },

  {
    "jiaoshijie/undotree",
    dependencies = { "nvim-lua/plenary.nvim" },
    lazy = true,
    opts = {},
  },

  {
    -- nnn.setup() pravi fifo kroz os.execute("mkfifo") (~30 ms), pa se
    -- učitava tek na prvi :NnnPicker
    "luukvbaal/nnn.nvim",
    cmd = { "NnnPicker", "NnnExplorer" },
    opts = { picker = { style = { border = "single" } } },
  },

  -- fallback tema: :colorscheme kanagawa
  { "rebelot/kanagawa.nvim", lazy = true },

  {
    "lewis6991/gitsigns.nvim",
    opts = { attach_to_untracked = true },
  },

  {
    -- Astrove blink mape ostaju (<C-Space> show, <CR> accept, <Tab>);
    -- ovo je samo moje ponašanje liste i ivice prozora
    "saghen/blink.cmp",
    opts = {
      signature = { enabled = true, window = { border = "single" } },
      completion = {
        list = { selection = { preselect = false, auto_insert = false } },
        documentation = { auto_show = true, window = { border = "single" } },
        menu = { border = "single" },
      },
    },
  },
}
