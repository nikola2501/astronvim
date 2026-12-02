-- Treesitter: highlight i indent preko AstroCore-a, nvim-treesitter samo
-- skida parsere.

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      highlight = true,
      indent = true,
      auto_install = true,
      ensure_installed = { "go", "lua", "markdown", "vim", "vimdoc", "zig", "c", "cpp", "odin", "rust" },
    },
  },
}
