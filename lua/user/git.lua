-- Git: :Greview, :Gchanged, :Gvdiff, :Glink, :Gpick, :Glog, :Gblame, :Gshow.
-- Iz mog starog configa (MY_nvim/init.lua), prenešeno 1:1.

local map = vim.keymap.set

-- `git -C` umesto traženja .git direktorijuma: u worktree-u ili submodule-u
-- .git je FAJL, i samo git zna gde je pravi root.
local function git_root()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then dir = vim.uv.cwd() end
  local r = vim.system({ "git", "-C", dir, "rev-parse", "--show-toplevel" }):wait()
  if r.code ~= 0 then return nil end
  return vim.trim(r.stdout)
end

-- core.quotepath=false da ne-ASCII putanja stigne kao ona sama, ne kao
-- \303\251 escape koje nikakvo kasnije parsiranje ne vraća
local function git(root, args)
  local cmd = { "git", "-c", "core.quotepath=false", unpack(args) }
  local r = vim.system(cmd, { cwd = root }):wait()
  return r.code == 0 and r.stdout or ""
end

-- origin/HEAD je autoritativan odgovor gde je postavljen; svež klon ga često
-- nema, otud pogađanje. Pinuj sa vim.g.git_base ako se trunk drugačije zove.
local function git_base(root, arg)
  if arg and arg ~= "" then return arg end
  if vim.g.git_base and vim.g.git_base ~= "" then return vim.g.git_base end
  local r = vim.system({ "git", "rev-parse", "--abbrev-ref", "origin/HEAD" }, { cwd = root }):wait()
  if r.code == 0 then
    local name = vim.trim(r.stdout)
    if name:find("/") then return name end
  end
  for _, c in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if vim.system({ "git", "rev-parse", "--verify", "--quiet", c }, { cwd = root }):wait().code == 0 then
      return c
    end
  end
  return nil
end

-- Commit iz kog je branch izrastao. Diff protiv njega umesto protiv vrha
-- bazne grane je ceo trik: main se pomera dok radiš, i diff protiv vrha
-- uvlači tuđe commite. Isto što PR stranica pokazuje.
local function git_merge_base(root, arg)
  local base = git_base(root, arg)
  if not base then
    vim.notify("no base branch found — :Greview <ref>", vim.log.levels.WARN)
    return nil
  end
  local r = vim.system({ "git", "merge-base", base, "HEAD" }, { cwd = root }):wait()
  if r.code ~= 0 or vim.trim(r.stdout) == "" then
    vim.notify("no common ancestor with " .. base, vim.log.levels.WARN)
    return nil
  end
  return base, vim.trim(r.stdout)
end

-- PR review živi u SVOM tabu: levo bazna verzija, desno pravi fajl (isti
-- bafer kao svuda, pa izmene odmah stižu u diff), dole quickfix. LSP skokovi
-- (gd, gr...) idu u RADNI tab, pa ne mogu da razbiju diff raspored —
-- <leader>go šeta između ta dva taba i pamti gde si stao.
local review = { tab = nil, work = nil }

local function tab_ok(t) return t and vim.api.nvim_tabpage_is_valid(t) end

local function review_wins()
  local base_win, file_win, qf_win
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(review.tab)) do
    local b = vim.api.nvim_win_get_buf(w)
    if vim.b[b].gdiff_base then base_win = w
    elseif vim.bo[b].buftype == "quickfix" then qf_win = w
    elseif vim.bo[b].buftype == "" then file_win = file_win or w end
  end
  return base_win, file_win, qf_win
end

local function diff_vs_base(file, line, base_ref, root)
  local full = root .. "/" .. file
  local key = full .. "@" .. base_ref

  if not tab_ok(review.tab) then
    review.work = vim.api.nvim_get_current_tabpage()
    vim.cmd("tabnew")
    review.tab = vim.api.nvim_get_current_tabpage()
  else
    vim.api.nvim_set_current_tabpage(review.tab)
  end

  local base_win, file_win, qf_win = review_wins()
  -- isti fajl, ista baza: diff ostaje, samo skok na hunk
  if base_win and file_win and vim.b[vim.api.nvim_win_get_buf(base_win)].gdiff_base == key then
    vim.api.nvim_set_current_win(file_win)
    vim.api.nvim_win_set_cursor(file_win, { math.min(line, vim.api.nvim_buf_line_count(0)), 0 })
    vim.cmd("normal! zz")
    return
  end

  -- drugi fajl: stara bazna strana se gasi, fajl prozor se reciklira
  if base_win then vim.api.nvim_win_close(base_win, true) end
  if file_win then vim.api.nvim_set_current_win(file_win)
  elseif qf_win then vim.api.nvim_set_current_win(qf_win); vim.cmd("aboveleft new") end
  vim.cmd("diffoff!")
  -- file je relativan na root (tako ga git show traži); edit mora na punu
  -- putanju da bi radio i kad cwd nije git root
  vim.cmd("edit +" .. line .. " " .. vim.fn.fnameescape(full))
  local ft = vim.bo.filetype
  -- nov fajl nema baznu verziju: diff protiv praznog, ceo fajl je dodat
  local result = vim.system({ "git", "show", base_ref .. ":" .. file }, { cwd = root }):wait()
  local content = result.code == 0 and result.stdout or ""
  vim.cmd("leftabove vnew")
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
  vim.bo.swapfile = false
  vim.b.gdiff_base = key
  vim.api.nvim_buf_set_name(0, "base://" .. base_ref:sub(1, 12) .. "/" .. file)
  vim.bo.filetype = ft
  if content ~= "" then
    local lines = vim.split(content, "\n")
    if lines[#lines] == "" then table.remove(lines) end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  end
  vim.bo.modifiable = false
  vim.cmd("diffthis")
  vim.cmd("wincmd p")
  vim.cmd("diffthis")
  vim.cmd("normal! zz")
  if not qf_win then
    vim.cmd("botright copen")
    vim.cmd("wincmd p")
  end
end

-- <leader>go: iz review taba u pravi fajl (radni tab, ista linija i kolona,
-- bez diffa — slobodan za LSP), a iz radnog taba nazad u review, tačno gde
-- si bio. Edit u radnom tabu je isti bafer, pa ga diff odmah vidi.
local function review_toggle()
  if not tab_ok(review.tab) then
    return vim.notify("no review open — :Greview / :Gchanged, then <CR>", vim.log.levels.WARN)
  end
  local cur = vim.api.nvim_get_current_tabpage()
  if cur ~= review.tab then
    review.work = cur
    vim.api.nvim_set_current_tabpage(review.tab)
    return
  end
  local _, file_win = review_wins()
  if not file_win then return end
  -- iz bazne strane: cursorbind drži desnu stranu na odgovarajućoj liniji
  local pos = vim.api.nvim_win_get_cursor(file_win)
  local buf = vim.api.nvim_win_get_buf(file_win)
  if not tab_ok(review.work) or review.work == review.tab then
    vim.cmd("tabnew")
    review.work = vim.api.nvim_get_current_tabpage()
  else
    vim.api.nvim_set_current_tabpage(review.work)
  end
  if vim.bo.buftype ~= "" then vim.cmd("wincmd p") end
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_win_set_cursor(0, pos)
  vim.cmd("normal! zz")
end

local function review_close()
  if not tab_ok(review.tab) then return end
  if #vim.api.nvim_list_tabpages() == 1 then
    vim.cmd("tabnew")
  end
  vim.cmd(vim.api.nvim_tabpage_get_number(review.tab) .. "tabclose")
  review.tab = nil
  if tab_ok(review.work) then vim.api.nvim_set_current_tabpage(review.work) end
end

-- PR review ide kroz quickfix (mape su dole, posle definicija): lista pamti
-- na kom si unosu, :cnext/:cprev idu redom, :copen vraća prozor sa istim
-- sadržajem i kursorom gde je stao.

-- --- GREVIEW: pregled sopstvenog brancha pre nego što ode van -----------
-- Port iz vim configa, ista merge-base logika, u quickfix umesto fzf:
--   :Greview [base]   promenjeni fajlovi, u quickfix
--   :Gchanged [base]  promenjene linije (bez baze: vs HEAD), <CR> skače na njih
--   :Gvdiff [base]    ovaj fajl pored svoje bazne verzije, ugrađeni diff
local function greview(arg)
  local root = git_root()
  if not root then
    return vim.notify("not a git repository", vim.log.levels.WARN)
  end
  local base, mb = git_merge_base(root, arg)
  if not mb then return end

  -- bez ...HEAD: i working tree se računa. Pre pusha, "različito od maina"
  -- uključuje i ono što još nije commitovano.
  local items = {}
  for line in git(root, { "diff", "--name-status", mb }):gmatch("[^\n]+") do
    local parts = vim.split(line, "\t")
    if #parts >= 2 then
      -- rename je R100<TAB>staro<TAB>novo; novo ime je gde je kod
      local path = parts[#parts]
      table.insert(items, { filename = root .. "/" .. path, lnum = 1,
        text = string.format("%-4s %s", parts[1], path) })
    end
  end
  -- i untracked: novi fajl koji još nije git add je i dalje deo "vs main"
  for f in git(root, { "ls-files", "--others", "--exclude-standard" }):gmatch("[^\n]+") do
    table.insert(items, { filename = root .. "/" .. f, lnum = 1,
      text = string.format("%-4s %s", "?", f) })
  end
  if #items == 0 then
    return vim.notify("no difference from " .. base)
  end
  -- context nosi bazu: <CR> u ovoj listi (autocmd dole) otvara diff vs baza
  vim.fn.setqflist({}, " ", { items = items, context = { pr_base = mb, root = root },
    title = string.format("vs %s — %d file%s", base, #items, #items == 1 and "" or "s") })
  vim.cmd("copen")
end

-- -U0: bez kontekst linija, pa je svaki hunk header tačno jedna promena i
-- broj linije u njemu je linija na koju se skače. Bez argumenta diff HEAD,
-- jer su staged i unstaged oboje "šta sam uradio"; sa bazom je to ceo branch.
local function gchanged(arg)
  local root = git_root()
  if not root then
    return vim.notify("not a git repository", vim.log.levels.WARN)
  end
  local against = "HEAD"
  if arg ~= "" then
    local _, mb = git_merge_base(root, arg)
    if not mb then return end
    against = mb
  end
  local items, file, want = {}, nil, nil
  for line in git(root, { "diff", against, "-U0" }):gmatch("[^\r\n]+") do
    local f = line:match("^%+%+%+ (.+)$")
    if f then
      file = f:gsub("^b/", "")
      want = nil
    else
      local lnum, ctx = line:match("^@@ %-%S+ %+(%d+),?%d* @@%s*(.*)$")
      if lnum then
        if file and file ~= "/dev/null" then
          -- kontekst iz hunk headera (git-ov xfuncname — funkcija u kojoj se
          -- promena desila) je fallback za hunk bez linije vredne citiranja
          table.insert(items, { filename = root .. "/" .. file,
            lnum = math.max(1, tonumber(lnum)), text = "", ctx = vim.trim(ctx) })
          want = #items
        end
      elseif want and line:match("^[+-]") and not line:match("^[+-][+-][+-]") then
        -- Modifikacija je '-' linija pa '+' linija. Pokaži '+': to je ono što
        -- je u fajlu u koji ćeš skočiti, pa lista i bafer govore isto. '-'
        -- ostaje samo kad hunk briše a ništa ne dodaje.
        if line:sub(1, 1) == "+" then
          items[want].text = vim.trim(line)
          want = nil
        elseif items[want].text == "" then
          items[want].text = vim.trim(line)
        end
      end
    end
  end
  if #items == 0 then
    return vim.notify("nothing changed since " .. (arg ~= "" and arg or "HEAD"))
  end
  for _, it in ipairs(items) do
    if it.text == "" then it.text = it.ctx end
    it.ctx = nil
  end
  -- <CR> otvara diff i ovde: vs HEAD pored HEAD verzije, sa bazom pored baze
  vim.fn.setqflist({}, " ", { items = items,
    context = { pr_base = against, root = root },
    title = "changed lines vs " .. (arg ~= "" and arg or "HEAD") })
  vim.cmd("copen")
end

-- Druga strana za trenutni fajl — postojeći diff_vs_base radi sve, ovo samo
-- nađe merge-base i javi kad je fajl nov pa nema s čim da se poredi.
local function gvdiff(arg)
  local root = git_root()
  if not root or vim.fn.expand("%:p") == "" then
    return vim.notify("no file in a git repository here", vim.log.levels.WARN)
  end
  local base, mb = git_merge_base(root, arg)
  if not mb then return end
  local rel = vim.fn.expand("%:p"):sub(#root + 2)
  if vim.system({ "git", "cat-file", "-e", mb .. ":" .. rel }, { cwd = root }):wait().code ~= 0 then
    return vim.notify(rel .. " is new since " .. base)
  end
  diff_vs_base(rel, vim.fn.line("."), mb, root)
end

vim.api.nvim_create_user_command("Greview", function(o) greview(o.args) end, { bar = true, nargs = "?" })
vim.api.nvim_create_user_command("Gchanged", function(o) gchanged(o.args) end, { bar = true, nargs = "?" })
vim.api.nvim_create_user_command("Gvdiff", function(o) gvdiff(o.args) end, { bar = true, nargs = "?" })
map("n", "<leader>B", "<cmd>Greview<cr>", { desc = "Greview — files vs base branch" })
-- <leader>S je Astrova Session grupa, pa Gchanged vs HEAD ide pored gh (vs baza)
map("n", "<leader>gH", "<cmd>Gchanged<cr>", { desc = "Gchanged — changed lines vs HEAD" })

-- PR review, quickfix umesto fzf-a. <CR> u listi otvori fajl (lista pamti
-- gde si stao), <leader>gv onda pokaže diff vs baza za taj fajl.
map("n", "<leader>gm", "<cmd>Greview<cr>", { desc = "PR files vs base — quickfix" })
map("n", "<leader>gh", function()
  local root = git_root()
  if not root then
    return vim.notify("not a git repository", vim.log.levels.WARN)
  end
  local base = git_base(root, "")
  if not base then
    return vim.notify("no base branch found — :Gchanged <ref>", vim.log.levels.WARN)
  end
  gchanged(base)
end, { desc = "PR hunks vs base — quickfix" })
map("n", "<leader>gv", "<cmd>Gvdiff<cr>", { desc = "Gvdiff — this file vs base version" })
-- <leader>go je Astrov "Git browse"; <leader>gl (Glink) radi to bolje, sa SHA
map("n", "<leader>go", review_toggle, { desc = "Review: diff <-> real file (LSP)" })
map("n", "<leader>gx", review_close, { desc = "Review: close the review tab" })

-- <CR> u PR listama (Greview / Gchanged) otvara diff u review tabu. Isti
-- fajl kao u diffu: samo skok na taj hunk, diff ostaje. Drugi fajl: diff se
-- prebaci na njega. Bez :cc — on bi fajl otvorio u bilo kom prozoru, pa i u
-- baznoj strani. Loclist i ostale liste rade standardni skok.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function(ev)
    vim.keymap.set("n", "<CR>", function()
      local lnum = vim.fn.line(".")
      if vim.fn.getwininfo(vim.fn.win_getid())[1].loclist == 1 then
        return vim.cmd(lnum .. "ll")
      end
      local ctx = vim.fn.getqflist({ context = 1 }).context
      if type(ctx) ~= "table" or not ctx.pr_base then
        return vim.cmd(lnum .. "cc")
      end
      local item = vim.fn.getqflist()[lnum]
      if not item or item.bufnr == 0 then return end
      vim.fn.setqflist({}, "a", { idx = lnum }) -- lista pamti gde si stao
      local rel = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(item.bufnr), ":p"):sub(#ctx.root + 2)
      diff_vs_base(rel, math.max(1, item.lnum), ctx.pr_base, ctx.root)
    end, { buffer = ev.buf, desc = "Open entry (PR list: diff vs base)" })
  end,
})

map("n", "]c", function()
  if vim.wo.diff then vim.cmd("norm! ]c") else vim.cmd("Gitsigns next_hunk") end
end, { desc = "Next hunk / diff change" })
map("n", "[c", function()
  if vim.wo.diff then vim.cmd("norm! [c") else vim.cmd("Gitsigns prev_hunk") end
end, { desc = "Prev hunk / diff change" })
map("n", "<leader>gb", "<cmd>Gitsigns toggle_current_line_blame<cr>", { desc = "Toggle git blame" })

-- --- GLINK: permalink na liniju -----------------------------------------
-- Ono što se lepi u review ili chat. Zakačen za commit SHA, nikad za granu:
-- link na granu pokazuje šta god ta grana kaže sledeće nedelje.
--   :Glink        ova linija       :'<,'>Glink   selekcija (#L10-L20)
--   :Glink!       samo kopiraj, bez otvaranja browsera

-- git@host:owner/repo.git, https://host/owner/repo.git i
-- ssh://git@host:22/owner/repo moraju svi da stignu na isto mesto
local function git_web_base(root)
  local r = vim.system({ "git", "remote", "get-url", vim.g.git_remote or "origin" },
    { cwd = root }):wait()
  if r.code ~= 0 then return nil end
  local url = vim.trim(r.stdout):gsub("%.git$", "")
  local rest
  if url:match("^https?://") then
    rest = url:gsub("^https?://", ""):gsub("^[^@/]*@", "")
  elseif url:match("^ssh://") then
    rest = url:gsub("^ssh://", ""):gsub("^[^@/]*@", "")
  else
    -- scp oblik, default za git@github.com:owner/repo — dvotačka je ovde
    -- separator, ne port
    rest = url:gsub("^[^@/]*@", ""):gsub(":", "/", 1)
  end
  -- ssh://host:22/owner/repo — portu nije mesto u web URL-u
  rest = rest:gsub("^([^/]+):%d+/", "%1/")
  local host = rest:match("^[^/]+")
  local path = rest:match("^[^/]+/(.+)$")
  if not host or not path then return nil end
  return "https://" .. host .. "/" .. path, host
end

-- samo ono što stvarno lomi URL; putanja nije query string
local function url_path(path)
  return (path:gsub('[ "#%%?]', function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

local function clip(text)
  vim.fn.setreg('"', text)
  vim.fn.setreg("+", text)
end

local function glink(line1, line2, copy_only)
  local root = git_root()
  local file = vim.fn.expand("%:p")
  if not root or file == "" then
    return vim.notify("no file in a git repository here", vim.log.levels.WARN)
  end
  local base, host = git_web_base(root)
  if not base then
    return vim.notify("no usable remote — set vim.g.git_remote", vim.log.levels.WARN)
  end
  local r = vim.system({ "git", "rev-parse", "HEAD" }, { cwd = root }):wait()
  if r.code ~= 0 or vim.trim(r.stdout) == "" then
    return vim.notify("no commit to pin to", vim.log.levels.WARN)
  end
  local sha = vim.trim(r.stdout)
  local rel = file:sub(#root + 2)

  -- GitLab stavlja /-/ na put i drugačije spaja opsege
  local style = vim.g.git_web_style or (host:lower():find("gitlab") and "gitlab" or "github")
  local frag = "#L" .. line1
  if line2 > line1 then
    frag = frag .. (style == "gitlab" and "-" or "-L") .. line2
  end
  local url = base .. (style == "gitlab" and "/-/blob/" or "/blob/")
    .. sha .. "/" .. url_path(rel) .. frag

  -- Dva načina da linija koju gledaš nije linija koju bi poslao, i oba su
  -- inače nečujna.
  local dirty = vim.system({ "git", "diff", "--quiet", "HEAD", "--", file },
    { cwd = root }):wait().code ~= 0
  local pushed = vim.trim(vim.system({ "git", "branch", "-r", "--contains", "HEAD" },
    { cwd = root }):wait().stdout or "") ~= ""

  clip(url)
  if not copy_only then vim.ui.open(url) end

  local note = {}
  if not pushed then table.insert(note, "commit not pushed — 404 until it is") end
  if dirty then table.insert(note, "file modified — line numbers may not match") end
  if #note == 0 then
    vim.notify(url)
  else
    vim.notify(url .. "  (" .. table.concat(note, "; ") .. ")", vim.log.levels.WARN)
  end
end

vim.api.nvim_create_user_command("Glink", function(o)
  glink(o.line1, o.line2, o.bang)
end, { bang = true, range = true })
map("n", "<leader>gl", "<cmd>Glink<cr>", { desc = "Permalink to this line" })
map("x", "<leader>gl", ":Glink<CR>", { silent = true, desc = "Permalink to selection" })

-- Otvori commit iz blame trenutne linije u browseru
map("n", "<leader>gc", function()
  local root = git_root()
  if not root then return end
  local base = git_web_base(root)
  if not base then return end
  local line = vim.fn.line(".")
  local file = vim.fn.expand("%:p")
  local out = vim.system({ "git", "blame", "-L", line .. "," .. line, "--porcelain", file },
    { cwd = root }):wait().stdout
  local commit = out and out:match("^(%x+)")
  if commit and commit ~= string.rep("0", 40) then
    vim.ui.open(base .. "/commit/" .. commit)
  end
end, { desc = "Open commit on GitHub" })

-- --- GIT ARHEOLOGIJA ----------------------------------------------------
-- U tuđem kodu pitanje je retko "gde je ovo" nego "zašto je ovo", i git je
-- jedini koji zna. Sve tri liste padaju u quickfix, a :Gshow pretvara bilo
-- koju njihovu liniju u commit koji ona imenuje.
--   :Gpick text   koji commit je uveo (ili uklonio) taj tekst
--   :Glog         commitovi koji su dirali ovaj fajl
--   :Gblame       commit iza linije pod kursorom
--   :Gshow [rev]  commit u celini — bez argumenta uzima hash sa ove linije
local git_last_rev = nil
local gpick_running = false

-- Pickaxe je jedina git komanda koja mora da diffuje svaki commit u
-- istoriji, pa za razliku od ostalih radi asinhrono. Sve ostalo ovde čita
-- log jednog fajla ili blame jedne linije i vraća se odmah.
local function gpick(text)
  local root = git_root()
  if not root then
    return vim.notify("not a git repository", vim.log.levels.WARN)
  end
  if gpick_running then
    return vim.notify("a git search is already running", vim.log.levels.WARN)
  end
  gpick_running = true
  local title = "git log -S " .. text
  vim.notify("… " .. title)
  -- -S je literalni string, ne šablon — cela poenta je da broji pojave
  -- umesto da matchuje linije, pa se commit pojavi samo kad je tekst
  -- stvarno dodao ili uklonio
  vim.system({ "git", "-c", "core.quotepath=false", "log", "--no-merges", "-n", "200",
    "--name-only", "--pretty=format:%h %ad %an %s", "--date=short", "-S", text },
    { cwd = root }, vim.schedule_wrap(function(r)
      gpick_running = false
      if r.code ~= 0 then
        return vim.notify("✗ " .. title, vim.log.levels.ERROR)
      end
      -- --name-only pod --pretty daje commit liniju, pa njene fajlove, pa
      -- praznu. Jedna stavka po fajlu, pa <CR> otvara ono što je commit
      -- dirao, a tekst nosi commit koji to objašnjava.
      local items, head = {}, nil
      for line in (r.stdout or ""):gmatch("[^\n]+") do
        local h = line:match("^([0-9a-f]+) ")
        if h and #h >= 7 then
          head = line
        elseif head then
          -- putanja je ona koju je commit dirao, što je za star commit
          -- možda preimenovano ili obrisano — reci to umesto da <CR>
          -- otvori prazan bafer sa imenom fajla koga nema
          local path = root .. "/" .. line
          table.insert(items, { filename = path, lnum = 1,
            text = string.format("%s  — %s%s", head, line,
              vim.fn.filereadable(path) == 1 and "" or "  (gone since)") })
        end
      end
      if #items == 0 then
        return vim.notify("no match: " .. title, vim.log.levels.WARN)
      end
      vim.fn.setqflist({}, " ", { title = title, items = items })
      vim.cmd("copen")
    end))
end

-- --follow da rename ne prekine istoriju. To je razlog što fajl u tuđem
-- repou izgleda tri commita star kad ima pet godina.
local function glog()
  local root = git_root()
  local file = vim.fn.expand("%:p")
  if not root or file == "" then
    return vim.notify("no file in a git repository here", vim.log.levels.WARN)
  end
  local items = {}
  for line in git(root, { "log", "--follow", "-n", "200",
    "--pretty=format:%h %ad %an %s", "--date=short", "--", file }):gmatch("[^\n]+") do
    -- svaka stavka pokazuje nazad na fajl, pa <CR> vraća na njega; :Gshow
    -- na liniji je ono što otvara commit
    table.insert(items, { filename = file, lnum = 1, text = line })
  end
  if #items == 0 then
    return vim.notify("no history for " .. vim.fn.fnamemodify(file, ":t"), vim.log.levels.WARN)
  end
  vim.fn.setqflist({}, " ",
    { title = "git log " .. vim.fn.fnamemodify(file, ":t"), items = items })
  vim.cmd("copen")
end

-- Jedna linija, u message prostoru. Blame prozor je nešto što mora da se
-- zatvori; odgovor na "ko je ovo napisao i zašto" dug je jednu rečenicu.
local function gblame()
  local root = git_root()
  local file = vim.fn.expand("%:p")
  if not root or file == "" then
    return vim.notify("no file in a git repository here", vim.log.levels.WARN)
  end
  local n = vim.fn.line(".")
  local out = git(root, { "blame", "-L", n .. "," .. n, "--porcelain", "--", file })
  if out == "" then
    return vim.notify("nothing to blame", vim.log.levels.WARN)
  end
  local hash = out:match("^(%S+)")
  -- sve nule su gitov način da kaže da linija još nije commitovana
  if hash:match("^0+$") then
    return vim.notify("not committed yet")
  end
  local author = out:match("\nauthor ([^\n]*)") or "?"
  local summary = out:match("\nsummary ([^\n]*)") or ""
  local atime = tonumber(out:match("\nauthor%-time (%d+)")) or 0
  git_last_rev = hash
  vim.notify(string.format("%s  %s  %s  %s", hash:sub(1, 9),
    os.date("%Y-%m-%d", atime), author, summary))
end

-- Bez argumenta revizija se čita sa trenutne linije, što je ono zbog čega
-- liste iznad vrede: :Gpick, :Glog i :Gblame sve stave hash tamo gde je
-- kursor već.
local function gshow(rev)
  local root = git_root()
  if not root then
    return vim.notify("not a git repository", vim.log.levels.WARN)
  end
  if rev == "" then
    rev = vim.fn.matchstr(vim.fn.getline("."), [[\<[0-9a-f]\{7,40}\>]])
  end
  if rev == "" then rev = git_last_rev or "" end
  if rev == "" then
    return vim.notify("no revision on this line — :Gshow <rev>", vim.log.levels.WARN)
  end
  local r = vim.system({ "git", "-c", "core.quotepath=false", "show", "--stat", "-p", rev },
    { cwd = root }):wait()
  if r.code ~= 0 then
    return vim.notify("no such revision: " .. rev, vim.log.levels.ERROR)
  end
  -- scratch prozor, obrisan na zatvaranje — ništa za održavanje i ništa za
  -- čuvanje. filetype=git je ugrađen: boji poruku i diff.
  vim.cmd("botright new " .. vim.fn.fnameescape("git show " .. rev))
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
  vim.bo.swapfile = false
  vim.bo.buflisted = false
  local lines = vim.split(r.stdout, "\n")
  if lines[#lines] == "" then table.remove(lines) end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = "git"
  vim.bo.modifiable = false
  vim.cmd("normal! gg")
end

vim.api.nvim_create_user_command("Gpick", function(o) gpick(o.args) end, { nargs = "+" })
vim.api.nvim_create_user_command("Glog", glog, { bar = true })
vim.api.nvim_create_user_command("Gblame", gblame, { bar = true })
vim.api.nvim_create_user_command("Gshow", function(o) gshow(o.args) end, { bar = true, nargs = "?" })
-- <leader>p je Astrova Packages grupa; k kao pic-k-axe
map("n", "<leader>gk", ":Gpick ", { desc = "Gpick — which commit introduced text" })
map("n", "<leader>P", function() gpick(vim.fn.expand("<cword>")) end,
  { desc = "Gpick word under cursor" })
map("n", "<leader>c", "<cmd>Glog<cr>", { desc = "Glog — commits touching this file" })
map("n", "<leader>A", "<cmd>Gblame<cr>", { desc = "Gblame — commit behind this line" })
map("n", "<leader>v", "<cmd>Gshow<cr>", { desc = "Gshow — commit named on this line" })
