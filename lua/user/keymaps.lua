-- Globalne mape iz mog starog configa (MY_nvim). Učitavaju se iz polish.lua,
-- posle Astrovih, pa pobeđuju kad se sudare. Odstupanja od starog configa:
--   <leader>u  -> <leader>U   undotree (<leader>u je Astrova UI-toggle grupa)
--   LSP mape (gd, gr, gi, K)  su u plugins/astrolsp.lua, ne ovde
--   bufferline -> Astrov tabline (Tab / S-Tab / C-1..4 rade isto)

local map = vim.keymap.set
local fzf = function() return require "fzf-lua" end

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "s", "<cmd>HopWord<cr>", { desc = "Hop to word" })

map("n", "<C-s>", "<cmd>w<cr>", { desc = "Save file" })
map("n", "<C-q>", "<cmd>bd<cr>", { desc = "Close buffer" })
map("n", "<C-g>", function() require("snacks").lazygit() end, { desc = "Open LazyGit" })
map("n", "<leader>?", function() fzf().keymaps() end, { desc = "Search keymaps" })
map("n", "<leader>U", function() require("undotree").toggle() end, { desc = "Toggle undotree" })

-- baferi: Astrov tabline umesto bufferline-a
local buf = function() return require "astrocore.buffer" end
map("n", "<Tab>", function() buf().nav(vim.v.count1) end, { desc = "Next buffer" })
map("n", "<S-Tab>", function() buf().nav(-vim.v.count1) end, { desc = "Previous buffer" })
for i = 1, 4 do
  map("n", "<C-" .. i .. ">", function() buf().nav_to(i) end, { desc = "Go to buffer " .. i })
end

-- neo-tree umesto nnn-a: otvori ga na trenutnom fajlu, isti taster zatvara.
-- <leader>e je opet Astrov Toggle Explorer, <leader>o fokus. Rename / move /
-- delete su u stablu (r / m / d) i javljaju se LSP-u (astrolsp file_operations).
-- ":Neotree toggle reveal" ne zatvara (reveal pobedi toggle), pa ručno
map("n", "<C-e>", function()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" then return vim.cmd "Neotree close" end
  end
  vim.cmd "Neotree reveal"
end, { desc = "Explorer at current file" })
-- <leader>cp je bio prefiks-sudar sa <leader>c (Glog): Glog je čekao timeout
map("n", "<leader>fy", function()
  local rel = vim.fn.expand "%:."
  vim.fn.setreg("+", rel)
  vim.notify("Copied: " .. rel)
end, { desc = "Copy relative path" })

-- prozori: C-h/j/k/l već radi Astrov smart-splits; strelice su moje
-- (Astro ih koristi za resize)
map("n", "<C-Left>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-Down>", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<C-Up>", "<C-w>k", { desc = "Move to top window" })
map("n", "<C-Right>", "<C-w>l", { desc = "Move to right window" })

-- fzf-lua. Ctrl-G prebacuje na fuzzy filter rezultata, F4 pali preview
map("n", "<C-f>", function() fzf().live_grep() end, { desc = "Live grep" })
map("n", "<C-p>", function() fzf().files() end, { desc = "Find files" })

-- Projekti iz ~/repos/me, najskorije menjani prvi
map("n", "<leader>fp", function()
  local root = vim.fn.expand "~/repos/me"
  local dirs = {}
  for name, type in vim.fs.dir(root) do
    if type == "directory" and name:sub(1, 1) ~= "." then
      local st = vim.uv.fs_stat(root .. "/" .. name)
      table.insert(dirs, { name = name, mtime = st and st.mtime.sec or 0 })
    end
  end
  table.sort(dirs, function(a, b) return a.mtime > b.mtime end)

  local entries = vim.tbl_map(function(d) return d.name end, dirs)
  fzf().fzf_exec(entries, {
    prompt = "Projects> ",
    actions = {
      ["default"] = function(selected)
        if not selected or not selected[1] then return end
        vim.cmd("cd " .. vim.fn.fnameescape(root .. "/" .. selected[1]))
        fzf().files()
      end,
    },
  })
end, { desc = "Open project" })

map("n", "<leader>dd", function() fzf().diagnostics_document() end, { desc = "Diagnostics (file)" })
map("n", "<leader>dw", function() fzf().diagnostics_workspace() end, { desc = "Diagnostics (workspace)" })
map("n", "<leader>ss", function() fzf().lsp_document_symbols() end, { desc = "Symbols (file)" })
map("n", "<leader>sw", function() fzf().lsp_workspace_symbols() end, { desc = "Symbols (workspace)" })
map("n", "<leader>gs", function() fzf().git_status() end, { desc = "Git status" })
map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<cr>", { desc = "Preview hunk" })
map("n", "<leader>gd", "<cmd>Gitsigns diffthis<cr>", { desc = "Diff vs index" })
map("n", "<leader>gD", "<cmd>Gitsigns diffthis ~<cr>", { desc = "Diff vs last commit" })

-- diagnostic float: Astrov gl / <leader>ld (<leader>e je vraćen neo-tree-u)

-- Harpoon
local harpoon = function() return require "harpoon" end
map("n", "<leader>a", function() harpoon():list():add() end, { desc = "Harpoon add file" })
map("n", "<leader>h", function() harpoon().ui:toggle_quick_menu(harpoon():list()) end, { desc = "Harpoon menu" })
map("n", "<leader>1", function() harpoon():list():select(1) end, { desc = "Harpoon jump to 1" })
map("n", "<leader>2", function() harpoon():list():select(2) end, { desc = "Harpoon jump to 2" })

-- man za reč pod kursorom: g2 sistemski pozivi (open, read), g3 libc
-- (fopen, printf). K ostaje LSP hover.
for _, sec in ipairs { 2, 3 } do
  map("n", "g" .. sec, function()
    local word = vim.fn.expand "<cword>"
    local ok, err = pcall(vim.cmd, ("Man %d %s"):format(sec, word))
    if not ok then vim.notify(("nema man %d %s"):format(sec, word), vim.log.levels.WARN) end
  end, { desc = "man " .. sec .. " za reč pod kursorom" })
end
