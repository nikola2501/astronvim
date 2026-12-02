# astronvim

My [AstroNvim](https://github.com/AstroNvim/AstroNvim) v7 config, with the
tools from my earlier `vim.pack` config ([minvim](https://github.com/nikola2501/minvim))
carried over: the **matrix** colorscheme, fzf-lua, hop, harpoon, undotree,
the async `:Make` build, git review/archaeology commands and surround.

Needs Neovim **0.12+**, `git`, `tree-sitter` CLI, `ripgrep`, `fzf`, a Nerd Font.

```sh
mv ~/.config/nvim ~/.config/nvim.bak          # back up what you have
git clone https://github.com/nikola2501/astronvim ~/.config/nvim
nvim                                           # plugins and Mason tools install on first start
```

## Layout

| path | what |
|---|---|
| `lua/community.lua` | AstroCommunity packs: **lua**, **go**, **cpp** (C/C++) |
| `lua/plugins/astrocore.lua` | options, Astro mappings switched off |
| `lua/plugins/astrolsp.lua` | format on save, extra servers (`ols`, `rust_analyzer`), LSP keys via fzf-lua |
| `lua/plugins/astroui.lua` | colorscheme: `matrix` |
| `lua/plugins/user.lua` | fzf-lua, hop, harpoon, undotree, kanagawa; blink and gitsigns tweaks |
| `lua/plugins/treesitter.lua` | parsers: go, c, cpp, odin, rust, zig, lua, vim, markdown |
| `lua/user/*.lua` | my keymaps and commands, loaded last from `lua/polish.lua` |
| `colors/matrix.lua`, `lua/matrix/palette.lua` | port of my Sublime theme "Cyanide - Matrix" |
| `compiler/odin.vim` | errorformat for `odin build` (nvim ships the rest) |
| `.clang-format` | Fleury style, used by clangd's format on save |

## Languages

- **Go** — `astrocommunity.pack.go`: gopls, gofumpt/goimports, delve, gopher.nvim
- **C/C++** — `astrocommunity.pack.cpp`: clangd + clangd_extensions, cmake-tools, codelldb
- **Odin** (`ols`) and **Rust** (`rust-analyzer`) are enabled when they are on `PATH`

## Keys

Leader is `Space`. Astro's own keys still work (`<leader>f…` find, `<leader>l…`
LSP, `<leader>u…` toggles); mine win where both exist.

| key | action |
|---|---|
| `s` | hop to word |
| `Ctrl+p` / `Ctrl+f` | find files / live grep (fzf-lua, fullscreen; `F4` preview) |
| `Ctrl+e` | neo-tree at the current file (again closes it); `r` `m` `d` in the tree rename / move / delete and tell the LSP |
| `Ctrl+g` | LazyGit |
| `Ctrl+s` / `Ctrl+q` | save / close buffer |
| `Tab` / `Shift+Tab`, `Ctrl+1..4` | next / previous buffer, go to buffer N |
| `Ctrl+arrows` | move between windows |
| `gd` `gr` `gi` `K` | definition, references, implementations (fzf-lua), hover |
| `<leader>e` / `<leader>o` | neo-tree: toggle / focus (Astro) |
| `gl` | diagnostic float (Astro) |
| `<leader>dd` / `<leader>dw` | diagnostics: file / workspace |
| `<leader>ss` / `<leader>sw` | symbols: file / workspace |
| `<leader>fp` | open a project from `~/repos/me` |
| `<leader>a` `<leader>h` `<leader>1` `<leader>2` | harpoon: add, menu, jump |
| `<leader>U` | undotree |
| `<leader>fy` | copy relative path |
| `<leader>?` | search keymaps |

### Build

`:Make` builds the project async into quickfix. The root is the nearest `.git`;
the command comes from the first of `build.sh`, `Makefile`, `go.mod`,
`Cargo.toml`, `package.json`. A `.vim-build` file in the root names targets,
one `name = command` per line.

| key | action |
|---|---|
| `<leader>m` / `<leader>M` / `<leader>R` | `:Make quick` / `full` / `release` |
| `:Make <arg>` | anything else is an argument: `:Make test` → `make test` |
| `:Compile <cmd>` | run any command into quickfix |

### Git

Review is always against the **merge base** with the trunk, so other people's
commits never show up. Pin the base with `vim.g.git_base`.

| key | action |
|---|---|
| `<leader>B` / `<leader>gm` | `:Greview` — files this branch changes |
| `<leader>gh` | changed hunks vs base |
| `<leader>gH` | `:Gchanged` — changed lines vs `HEAD` |
| `<leader>gv` | `:Gvdiff` — this file beside its base version |
| `<CR>` in those lists | diff in a dedicated **review tab** (base left, real file right, quickfix below). Same file: jumps to that hunk, the diff stays. A new file diffs against empty |
| `<leader>go` | review tab → the real file in the work tab, same line (free for LSP `gd`/`gr`); again → back to the diff where you left it |
| `<leader>gx` | close the review tab |
| `<leader>gk` / `<leader>P` | `:Gpick` — commit that introduced a text / the word under the cursor |
| `<leader>c` | `:Glog` — commits touching this file |
| `<leader>A` | `:Gblame` — one-line blame |
| `<leader>v` | `:Gshow` — the commit named on this line |
| `<leader>gl` | `:Glink` — permalink to the line / selection (`:Glink!` copies only) |
| `<leader>gc` | open the blame commit in the browser |
| `<leader>gs` `<leader>gp` `<leader>gd` `<leader>gD` `<leader>gb` | git status, preview hunk, diff vs index / last commit, line blame |
| `]c` / `[c` | next / previous hunk (diff change in diff mode) |

### Surround

| key | action |
|---|---|
| `<leader>y{motion}{char}` | surround the motion (`(` pads: `( x )`, `)` does not) |
| `<leader>y{char}` (visual) | surround the selection |
| `<leader>Y{char}` | surround the line's text |
| `<leader>x{char}` | delete the surrounding pair |
| `<leader>C{old}{new}` | change the pair |

### Moved from minvim

Three keys collided with whole AstroNvim groups, so they moved:

| was | now | because |
|---|---|---|
| `<leader>u` undotree | `<leader>U` | `<leader>u` is Astro's UI toggles |
| `<leader>p` Gpick | `<leader>gk` | `<leader>p` is Astro's Packages |
| `<leader>S` Gchanged | `<leader>gH` | `<leader>S` is Astro's Sessions |

`<leader>x` stays surround-delete; Astro's `<leader>xq` / `<leader>xl` are off
(`:copen` / `:lopen`).

## License

BSD 3-Clause — see [LICENSE](LICENSE).
