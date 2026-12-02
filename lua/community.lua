-- AstroCommunity: import any community modules here
-- We import this file in `lazy_setup.lua` before the `plugins/` folder.
-- This guarantees that the specs are processed before any user plugins.

---@type LazySpec
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.lua" },
  { import = "astrocommunity.pack.go" }, -- gopls, gofumpt/goimports, delve, gopher.nvim
  { import = "astrocommunity.pack.cpp" }, -- clangd + clangd_extensions, cmake, codelldb
}
