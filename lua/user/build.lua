-- :Compile i :Make — async build projekta u quickfix.
-- Iz mog starog configa (MY_nvim/init.lua), prenešeno 1:1.

local map = vim.keymap.set

-- --- COMPILE MODE ---
local function run_compile(cmd_str)
  if cmd_str == "" then cmd_str = "go build" end
  local qf_title = "Compile: " .. cmd_str

  -- Resetuj qf listu
  vim.fn.setqflist({}, 'r', { title = qf_title, items = {} })
  vim.cmd("copen")

  local function append_to_qf(data)
    if not data or (table.concat(data) == "") then return end
    vim.fn.setqflist({}, 'a', { title = qf_title, lines = data })
    vim.cmd("cbottom")
  end

  vim.fn.jobstart(cmd_str, {
    stdout_buffered = false,
    on_stdout = function(_, data) append_to_qf(data) end,
    on_stderr = function(_, data) append_to_qf(data) end,
    on_exit = function(_, code)
      local msg = code == 0 and "--- Success ---" or "--- Error: " .. code .. " ---"
      vim.fn.setqflist({}, 'a', { items = { { text = msg } } })
      vim.cmd("cbottom")
    end,
  })
end

vim.api.nvim_create_user_command('Compile', function(opts) run_compile(opts.args) end, { nargs = "*" })

-- --- MAKE: build projekta, async, u quickfix ----------------------------
-- errorformat ne živi ovde. Nvim isporučuje ~130 compiler fajlova (go,
-- cargo, gcc, tsc...), svaki sa svojim makeprg i efm. Odin je jedini koji
-- fali, pa živi u compiler/odin.vim pored ovog fajla. Ova tabela samo
-- mapira filetype na ime kompajlera kad se razlikuju.
local compilers = { rust = "cargo", c = "gcc", cpp = "gcc",
  javascript = "eslint", typescript = "tsc" }
local have_compiler = {}

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    local name = compilers[ev.match] or ev.match
    if name == "" then return end
    if have_compiler[name] == nil then -- globpath je spor, pa se odgovor kešira
      have_compiler[name] =
        vim.fn.globpath(vim.o.runtimepath, "compiler/" .. name .. ".vim") ~= ""
        or vim.fn.globpath(vim.o.runtimepath, "compiler/" .. name .. ".lua") ~= ""
    end
    if have_compiler[name] then vim.cmd("compiler " .. name) end
  end,
})

-- Build pripada PROJEKTU, ne baferu. Da je efm ostao buffer-local, build
-- pokrenut iz quickfix prozora — a tačno tu te copen ostavi posle pada —
-- pokupio bi default efm i izlaz bi stigao bez lokacija za skakanje. Otud
-- posebno zapamćen efm poslednjeg pravog bafera.
-- vim.o a ne vim.bo: errorformat je global-local opcija, i vim.bo joj vraća
-- LOKALNU vrednost — praznu dok je compiler ne setuje. vim.o daje efektivnu.
local ctx_efm = vim.o.errorformat
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    if vim.bo.buftype == "" and vim.fn.expand("%") ~= "" then
      ctx_efm = vim.o.errorformat
    end
  end,
})

-- Kako se projekat gradi: prvi marker nađen idući NAGORE pobeđuje, pa
-- projektov sopstveni skript bije goli kompajler. Novi jezik je jedna
-- linija ovde.
local builders = {
  { "build.sh", "./build.sh" },
  { "Makefile", "make" },
  { "go.mod", "go build ./..." },
  { "Cargo.toml", "cargo build" },
  { "package.json", "npm run build" },
}

-- koren projekta: najbliži predak sa .git, inače direktorijum fajla
local function build_root()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then dir = vim.uv.cwd() end
  local git = vim.fs.find(".git", { path = dir, upward = true })[1]
  return git and vim.fs.dirname(git) or dir
end

-- Imenovani targeti, po projektu. Fajl .vim-build u korenu (isti koji čita
-- i vim config), jedan po liniji:
--
--     quick   = ./build.sh game
--     full    = ./build.sh
--     release = ./build.sh release
--
-- Ništa se ne izvršava kao kod — samo ime = komanda — pa je fajl bezbedan
-- za čitanje i u projektu koji nije tvoj. Bez njega svaki target pada na
-- komandu iz builders tabele.
local function build_targets(root)
  local t = {}
  local f = io.open(root .. "/.vim-build")
  if f then
    for line in f:lines() do
      local k, v = line:match("^%s*([%w_%-]+)%s*=%s*(.-)%s*$")
      if k then t[k] = v end
    end
    f:close()
  end
  return t
end

local function build_config(target)
  local root = build_root()
  local efm = vim.bo.buftype == "" and vim.o.errorformat or ctx_efm

  local base
  for _, b in ipairs(builders) do
    if vim.uv.fs_stat(root .. "/" .. b[1]) then
      base = b[2]
      break
    end
  end
  base = base or vim.o.makeprg

  local targets = build_targets(root)
  local name = target ~= "" and target or "full"
  local prg
  if targets[name] then
    prg = targets[name]
  elseif name == "quick" or name == "full" or name == "release" then
    -- rezervisan target koji projekat nije definisao -> običan build.
    -- NE dodaje se kao argument: 'go build ./... release' je besmislica.
    prg = base
  else
    -- sve ostalo je argument: :Make test -> make test
    prg = base .. " " .. name
  end
  return { prg = prg, efm = efm, dir = root }
end

local make_running = false
local function async_make(args)
  if make_running then
    return vim.notify("build already running", vim.log.levels.WARN)
  end
  local cfg = build_config(args)
  make_running = true
  vim.notify("… " .. cfg.prg)
  -- job ide iz korena projekta, pa nvim ne mora biti pokrenut tamo
  vim.system({ "/bin/sh", "-c", cfg.prg }, { cwd = cfg.dir },
    vim.schedule_wrap(function(r)
      make_running = false
      local lines = vim.split((r.stdout or "") .. (r.stderr or ""), "\n")
      while lines[#lines] == "" do table.remove(lines) end
      -- Kompajleri prijavljuju putanje relativne na koren projekta, a vim ih
      -- razrešava prema SVOM radnom direktorijumu — pa se lista pravi sa
      -- radnim direktorijumom na korenu, gde se putanje razrešavaju.
      local prev = vim.fn.chdir(cfg.dir)
      vim.fn.setqflist({}, " ", { title = cfg.prg, lines = lines, efm = cfg.efm })
      -- build pao a errorformat nije prepoznao ništa (recimo shell greška):
      -- sirov izlaz bije praznu listu
      if r.code ~= 0 and #vim.fn.getqflist() == 0 then
        vim.fn.setqflist({}, " ", { title = cfg.prg, lines = lines, efm = "%m" })
      end
      if prev ~= "" then vim.fn.chdir(prev) end
      if r.code == 0 then
        vim.cmd("cclose")
        vim.notify("✓ " .. cfg.prg)
      else
        vim.cmd("copen")
        vim.notify("✗ " .. cfg.prg .. " — " .. #vim.fn.getqflist() .. " in list",
          vim.log.levels.ERROR)
      end
    end))
end

vim.api.nvim_create_user_command("Make", function(o) async_make(o.args) end, { nargs = "*" })
map("n", "<leader>m", "<cmd>Make quick<cr>", { desc = "Make quick" })
map("n", "<leader>M", "<cmd>Make full<cr>", { desc = "Make full" })
map("n", "<leader>R", "<cmd>Make release<cr>", { desc = "Make release" })
