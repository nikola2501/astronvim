-- Mason alati van community pack-ova (Go i C/C++ pack-ovi dodaju svoje).

---@type LazySpec
return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = {
        "lua-language-server",
        "stylua",
      },
    },
  },
}
