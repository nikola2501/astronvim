-- Isticanje reči pod kursorom.
-- Iz mog starog configa (MY_nvim/init.lua), prenešeno 1:1.


-- --- CURSORWORD ---------------------------------------------------------
-- Sve pojave reci pod kursorom, tise od #. Boja se racuna kao mesavina
-- Normal bg i fg pa radi i na kanagawa i na topo-light bez rucnog stelovanja;
-- CW_STRENGTH je jedini regulator, vece = jace.
local CW_STRENGTH = 0.28
local CW_DELAY = 120

local function cw_set_hl()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  if not (normal.bg and normal.fg) then
    -- Tema ne daje oba, oslanjamo se na njen LSP reference highlight
    vim.api.nvim_set_hl(0, "CursorWord", { link = "LspReferenceText" })
    return
  end
  local function mix(shift)
    local b, f = math.floor(normal.bg / shift) % 256, math.floor(normal.fg / shift) % 256
    return math.floor(b + (f - b) * CW_STRENGTH + 0.5)
  end
  vim.api.nvim_set_hl(0, "CursorWord",
    { bg = string.format("#%02x%02x%02x", mix(65536), mix(256), mix(1)) })
end

-- Match je window-local, pa i id mora biti: jedan globalni id bi pri skoku u
-- drugi split brisao match iz pogresnog prozora.
local function cw_clear()
  if vim.w.cursorword_match_id then
    pcall(vim.fn.matchdelete, vim.w.cursorword_match_id)
    vim.w.cursorword_match_id = nil
  end
end

local function cw_apply()
  if not vim.api.nvim_win_is_valid(vim.api.nvim_get_current_win()) then return end
  cw_clear()
  if vim.bo.buftype ~= "" then return end
  local word = vim.fn.expand("<cword>")
  -- Cisti brojevi se preskacu: kursor na 0 bi zapalio pola fajla
  if not word:match("^[%w_]+$") or word:match("^%d+$") then return end
  -- \C je obavezno: matchadd slusa ignorecase, a on je ovde upaljen, pa bi
  -- kursor na total palio i Total i TOTAL.
  -- Prioritet -1 gura ovo ISPOD hlsearch, da / i # ostanu citljivi preko njega
  vim.w.cursorword_match_id = vim.fn.matchadd(
    "CursorWord", [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]], -1)
end

local cw_timer = assert(vim.uv.new_timer())
local cw_group = vim.api.nvim_create_augroup("CursorWordHl", { clear = true })
-- Wrap se pravi jednom, ne u callbacku: inace je jedna nova closure na svaki
-- pomeraj kursora, sto je GC smece bez ikakve svrhe.
local cw_scheduled = vim.schedule_wrap(cw_apply)

vim.api.nvim_create_autocmd({ "CursorMoved", "WinEnter", "BufEnter" }, {
  group = cw_group,
  callback = function()
    cw_timer:stop()
    cw_timer:start(CW_DELAY, 0, cw_scheduled)
  end,
})

vim.api.nvim_create_autocmd({ "InsertEnter", "WinLeave" }, {
  group = cw_group,
  callback = function()
    cw_timer:stop()
    cw_clear()
  end,
})

vim.api.nvim_create_autocmd("ColorScheme", { group = cw_group, callback = cw_set_hl })
cw_set_hl()
