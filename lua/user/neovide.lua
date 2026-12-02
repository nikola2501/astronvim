-- Neovide zoom. Neovide nema ugradjen zoom, pa se scale_factor menja rucno.

if vim.g.neovide then
  -- instalirani nerd fontovi: MesloLGS / FantasqueSansM
  -- vim.o.guifont = "MesloLGS Nerd Font:h12"

  vim.g.neovide_scale_factor = vim.g.neovide_scale_factor or 1.0
  local function zoom(delta)
    vim.g.neovide_scale_factor = math.max(0.5, math.min(3.0, vim.g.neovide_scale_factor * delta))
  end

  vim.keymap.set({ "n", "i", "v" }, "<C-=>", function() zoom(1.1) end, { desc = "Zoom in" })
  vim.keymap.set({ "n", "i", "v" }, "<C-->", function() zoom(1 / 1.1) end, { desc = "Zoom out" })
  vim.keymap.set({ "n", "i", "v" }, "<C-0>", function() vim.g.neovide_scale_factor = 1.0 end, { desc = "Zoom reset" })
end
