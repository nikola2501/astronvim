-- AstroLSP. gopls i clangd dolaze iz community pack-ova (community.lua);
-- ovde su ostali serveri iz starog configa i LSP mape preko fzf-lua.
-- LSP mape moraju ovde, ne u lua/user/: Astro ih postavlja buffer-local na
-- LspAttach, pa bi globalna mapa izgubila od njegovog gd.

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    features = {
      codelens = true,
      inlay_hints = false,
      semantic_tokens = true,
    },
    formatting = {
      format_on_save = { enabled = true },
      timeout_ms = 1000,
    },
    -- serveri instalirani van mason-a (rust-analyzer iz rustup-a, ols ručno)
    servers = { "ols", "rust_analyzer" },
    config = {
      ["*"] = { root_markers = { ".git", "go.mod", "Cargo.toml" } },
    },
    mappings = {
      n = {
        gd = {
          function() require("fzf-lua").lsp_definitions { jump1 = true } end,
          desc = "LSP go to definition",
          cond = "textDocument/definition",
        },
        gr = {
          function() require("fzf-lua").lsp_references() end,
          desc = "LSP references",
          cond = "textDocument/references",
        },
        gi = {
          function() require("fzf-lua").lsp_implementations() end,
          desc = "LSP implementations",
          cond = "textDocument/implementation",
        },
        K = {
          function() vim.lsp.buf.hover { border = "single" } end,
          desc = "LSP hover docs",
          cond = "textDocument/hover",
        },
        gD = {
          function() vim.lsp.buf.declaration() end,
          desc = "Declaration of current symbol",
          cond = "textDocument/declaration",
        },
      },
    },
  },
}
