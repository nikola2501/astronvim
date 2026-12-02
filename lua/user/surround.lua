-- Surround: <leader>y / Y / x / C.
-- Iz mog starog configa (MY_nvim/init.lua), prenešeno 1:1.

local map = vim.keymap.set

-- --- SURROUND -----------------------------------------------------------
-- Vim već ima text objekte: ci", di( i ya[ svi rade. Ono za šta nema reč je
-- menjanje ili uklanjanje samih graničnika.
--   <Space>y{motion}{char}   opkoli ono što motion pokriva
--   <Space>Y{char}           opkoli tekst ove linije
--   <Space>x{char}           obriši okružujući par
--   <Space>C{old}{new}       promeni jedan par u drugi
--   <Space>y{char}           u vizuelnom modu, opkoli selekciju
--
-- OTVARAJUĆI karakter dodaje razmak iznutra — <Space>yiw( daje ( word ) — a
-- zatvarajući ne: <Space>yiw) daje (word). b, r, B i a su zatvarajući oblici
-- (, [, { i <. To je konvencija vim-surround-a i vredi je zadržati.
local surround_pairs = {
  ["("] = { "(", ")" }, ["["] = { "[", "]" }, ["{"] = { "{", "}" }, ["<"] = { "<", ">" },
}
local surround_closers = {
  [")"] = "(", ["]"] = "[", ["}"] = "{", [">"] = "<",
  b = "(", r = "[", B = "{", a = "<",
}

-- dva stringa kojima se obavija, ili nil
local function surround_wrap(ch)
  local p = surround_pairs[ch]
  if p then return { p[1] .. " ", " " .. p[2] } end
  local o = surround_closers[ch]
  if o then return { surround_pairs[o][1], surround_pairs[o][2] } end
  if ch == "'" or ch == '"' or ch == "`" then return { ch, ch } end
  return nil
end

-- text objekat koji karakter imenuje, uvek u otvarajućem obliku, pa x( i x)
-- traže istu stvar
local function surround_obj(ch)
  if surround_pairs[ch] then return ch end
  if surround_closers[ch] then return surround_closers[ch] end
  if ch == "'" or ch == '"' or ch == "`" then return ch end
  return nil
end

-- bajt offset odmah iza karaktera koji počinje na bajt koloni c
local function surround_after(line, c)
  if c - 1 >= #line then return #line end
  local ch = vim.fn.matchstr(line, ".", c - 1)
  return ch == "" and #line or c - 1 + #ch
end

-- [[l1,c1],[l2,c2]] text objekta na kursoru, ili nil kad nije našao ništa.
-- Vizuelni markeri se prvo čiste jer ih text objekat koji ne uspe ostavi
-- gde su bili, a drugog načina da se to vidi nema. Kursor se vraća jer ga
-- selekcija pomera, a pozivalac možda ima drugi objekat da pita sa istog mesta.
local function surround_region(obj, ai)
  local at = vim.fn.getcurpos()
  vim.fn.setpos("'<", { 0, 0, 0, 0 })
  vim.fn.setpos("'>", { 0, 0, 0, 0 })
  pcall(vim.cmd, 'silent! execute "normal! v' .. ai .. vim.fn.escape(obj, '"\\') .. '\\<Esc>"')
  local s, e = vim.fn.getpos("'<"), vim.fn.getpos("'>")
  vim.fn.setpos(".", at)
  if s[2] == 0 or e[2] == 0 then return nil end
  return { { s[2], s[3] }, { e[2], e[3] } }
end

-- Gde su graničnici oko kursora, kao bajt offseti u svojim linijama — nil
-- kad ih nema. Svaki slučaj se potvrđuje gledanjem nađenih karaktera, ne
-- verovanjem text objektu: onaj koji ne uspe ostavi markere na kursoru, što
-- je sasvim ispravan region od jednog karaktera.
local function surround_find(ch)
  local obj = surround_obj(ch)
  if not obj then return nil end

  if obj == "'" or obj == '"' or obj == "`" then
    -- a" povlači i prateći razmak, koji x" ne sme da obriše, pa su navodnici
    -- pojedinačni karakteri sa obe strane UNUTRAŠNJEG regiona
    local r = surround_region(obj, "i")
    if not r then return nil end
    local l1, c1, l2, c2 = r[1][1], r[1][2], r[2][1], r[2][2]
    if c1 < 2 then return nil end
    local e = surround_after(vim.fn.getline(l2), c2)
    if vim.fn.getline(l1):sub(c1 - 1, c1 - 1) ~= obj then return nil end
    if vim.fn.getline(l2):sub(e + 1, e + 1) ~= obj then return nil end
    return { l1 = l1, open_from = c1 - 2, open_to = c1 - 1,
      l2 = l2, close_from = e, close_to = e + 1 }
  end

  local r = surround_region(obj, "a")
  if not r then return nil end
  local l1, c1, l2, c2 = r[1][1], r[1][2], r[2][1], r[2][2]
  local o, c = surround_pairs[obj][1], surround_pairs[obj][2]
  if vim.fn.getline(l1):sub(c1, c1) ~= o then return nil end
  if vim.fn.getline(l2):sub(c2, c2) ~= c then return nil end
  local res = { l1 = l1, open_from = c1 - 1, open_to = c1,
    l2 = l2, close_from = c2 - 1, close_to = c2 }
  -- ( foo ) je ono što je yiw( proizveo, pa x( mora da povuče i padding ili
  -- njih dvoje nisu round trip
  if l1 == l2 and res.close_from - res.open_to >= 2
    and vim.fn.getline(l1):sub(res.open_to + 1, res.open_to + 1) == " "
    and vim.fn.getline(l1):sub(res.close_from, res.close_from) == " " then
    res.open_to = res.open_to + 1
    res.close_from = res.close_from - 1
  end
  return res
end

-- prvo zatvarajući graničnik, jer njegova zamena ne može da pomeri otvarajući
local function surround_replace(r, open, close)
  local line = vim.fn.getline(r.l2)
  vim.fn.setline(r.l2, line:sub(1, r.close_from) .. close .. line:sub(r.close_to + 1))
  line = vim.fn.getline(r.l1)
  vim.fn.setline(r.l1, line:sub(1, r.open_from) .. open .. line:sub(r.open_to + 1))
end

-- obavij tekst između dva bajt offseta, kraj prvi iz istog razloga
local function surround_insert(l1, from, l2, to, open, close)
  local view = vim.fn.winsaveview()
  local line = vim.fn.getline(l2)
  vim.fn.setline(l2, line:sub(1, to) .. close .. line:sub(to + 1))
  line = vim.fn.getline(l1)
  vim.fn.setline(l1, line:sub(1, from) .. open .. line:sub(from + 1))
  vim.fn.winrestview(view)
end

-- karakter koji kaže čime se obavija, pročitan POSLE motiona — redosled
-- kojim vim-surround pita, i razlog što ovo uopšte može biti operator
local function surround_ask()
  local ch = vim.fn.getcharstr()
  local w = surround_wrap(ch)
  if not w then
    vim.notify("no surround for " .. vim.fn.strtrans(ch), vim.log.levels.WARN)
  end
  return w
end

function _G.surround_operator(type)
  if type == "block" then
    return vim.notify("surround does not do blockwise", vim.log.levels.WARN)
  end
  local w = surround_ask()
  if not w then return end
  local l1, l2 = vim.fn.line("'["), vim.fn.line("']")
  local from, to
  if type == "line" then
    -- linijski motion znači TEKST tih linija: graničnici idu oko koda, od
    -- uvlačenja do kraja, ne na svoje linije
    from = #vim.fn.getline(l1):match("^%s*")
    to = #vim.fn.getline(l2)
  else
    from = vim.fn.col("'[") - 1
    to = surround_after(vim.fn.getline(l2), vim.fn.col("']"))
  end
  surround_insert(l1, from, l2, to, w[1], w[2])
end

map("n", "<leader>y", function()
  vim.o.operatorfunc = "v:lua.surround_operator"
  return "g@"
end, { expr = true, desc = "Surround {motion}{char}" })

map("n", "<leader>Y", function()
  local w = surround_ask()
  if not w then return end
  local n = vim.fn.line(".")
  local line = vim.fn.getline(n)
  if line:match("^%s*$") then return end
  surround_insert(n, #line:match("^%s*"), n, #line, w[1], w[2])
end, { desc = "Surround line" })

map("n", "<leader>x", function()
  local ch = vim.fn.getcharstr()
  local r = surround_find(ch)
  if not r then
    return vim.notify("no surrounding " .. vim.fn.strtrans(ch), vim.log.levels.WARN)
  end
  local view = vim.fn.winsaveview()
  surround_replace(r, "", "")
  vim.fn.winrestview(view)
end, { desc = "Delete surrounding pair" })

map("n", "<leader>C", function()
  local old = vim.fn.getcharstr()
  local new = vim.fn.getcharstr()
  local r = surround_find(old)
  if not r then
    return vim.notify("no surrounding " .. vim.fn.strtrans(old), vim.log.levels.WARN)
  end
  local w = surround_wrap(new)
  if not w then
    return vim.notify("no surround for " .. vim.fn.strtrans(new), vim.log.levels.WARN)
  end
  local view = vim.fn.winsaveview()
  surround_replace(r, w[1], w[2])
  vim.fn.winrestview(view)
end, { desc = "Change surrounding pair" })

map("x", "<leader>y", function()
  local vmode = vim.fn.mode()
  -- izlazak iz vizuelnog moda postavlja '< i '>
  vim.cmd('execute "normal! \\<Esc>"')
  if vmode == "\22" then
    return vim.notify("surround does not do blockwise", vim.log.levels.WARN)
  end
  local w = surround_ask()
  if not w then return end
  local l1, l2 = vim.fn.line("'<"), vim.fn.line("'>")
  local from, to
  if vmode == "V" then
    from = #vim.fn.getline(l1):match("^%s*")
    to = #vim.fn.getline(l2)
  else
    from = vim.fn.col("'<") - 1
    to = surround_after(vim.fn.getline(l2), vim.fn.col("'>"))
  end
  surround_insert(l1, from, l2, to, w[1], w[2])
end, { desc = "Surround selection" })
