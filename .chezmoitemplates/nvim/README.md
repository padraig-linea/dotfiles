# Neovim config (for VS Code via `vscode-neovim`)

This config is built for the [`asvetliakov.vscode-neovim`](https://github.com/vscode-neovim/vscode-neovim)
extension. Inside VS Code, Neovim handles **motions, editing, text objects,
registers, and macros**; VS Code handles **everything else** (UI, LSP,
completion, file tree, search, terminal, scrolling, line numbers). Anything
VS Code-specific is gated behind `vim.g.vscode`, so the config still works if you
ever launch standalone Neovim.

Standalone Neovim is also the git diff tool over SSH. `git difftool` opens
`nvimdiff`, and `gdv` opens diffview. A few standalone-only plugins support
this. None of them load under VS Code.

## Layout

```
init.lua                  leader + bootstrap
lua/config/options.lua    options (display opts only apply to standalone nvim)
lua/config/keymaps.lua    keymaps (universal + a vim.g.vscode branch)
lua/config/diff.lua       diff-mode tweaks (standalone only)
lua/config/lazy.lua       lazy.nvim bootstrap
lua/plugins/*.lua         plugin specs (see Plugins)
doc/my-keys.txt           key cheat sheet, open with :h my-keys
```

## Plugins

Picked to be vscode-neovim-safe (they operate on buffer text, not the UI):

- **flash.nvim** — `s` to jump anywhere on screen.
- **nvim-surround** — `ys`/`cs`/`ds` to add/change/delete surrounding pairs.
- **targets.vim** — richer text objects (`ci,`, `din(`, seeking `I`/`A`, ...).

Standalone only (`cond = not vim.g.vscode`), for git and diffs:

- **gitsigns.nvim** — git change signs in the gutter, plus stage, reset,
  preview and blame for hunks.
- **diffview.nvim** — one tab to review all changed files, file history and
  merges.
- **which-key.nvim** — press `<space>` and pause to list the next keys.
- **nvim-web-devicons** — Nerd Font icons for which-key and diffview.
- **github-nvim-theme** — `github_light` colorscheme. diffview and nvimdiff use
  its diff colours.

On first launch lazy.nvim clones itself and installs these. Manage them with
`:Lazy`.

## Keymaps

Leader is `<space>`.

### Universal (VS Code + standalone)

| Key | Action |
| --- | --- |
| `<Esc>` (normal) | clear search highlight |
| `<` / `>` (visual) | indent, keep selection |
| `<leader>p` (visual) | paste over selection without losing the register |
| `<leader>d` | delete to black-hole register |
| `<leader>y` / `<leader>Y` | yank to system clipboard |
| `J` | join lines, keep cursor put |
| `s` | flash jump (plugin) |

### VS Code only — code navigation

| Key | Action |
| --- | --- |
| `gd` / `gD` | go to definition / declaration |
| `gr` / `gi` / `gy` | references / implementation / type definition |
| `K` | hover |
| `[d` / `]d` | previous / next diagnostic |
| `<leader>cr` | rename symbol |
| `<leader>ca` | code action / quick fix |
| `<leader>cf` | format document (or selection in visual) |
| `<leader>cp` | peek definition |
| `<leader>cR` | refactor menu |
| `<leader>cs` | source action (organize imports, ...) |
| `gcc` / `gc` (visual) | toggle comment (language-aware) |

### VS Code only — files, windows, terminal

| Key | Action |
| --- | --- |
| `<leader><leader>` / `<leader>ff` | quick open file |
| `<leader>fg` | find in files |
| `<leader>fs` | go to symbol in file |
| `<leader>fc` | command palette |
| `<leader>fr` | recent files |
| `<leader>w` | save |
| `<leader>e` | toggle sidebar |
| `<leader>xx` | problems panel |
| `]c` / `[c` | next / previous git change |
| `<leader>gg` | source control view |
| `<S-h>` / `<S-l>` | previous / next editor tab |
| `<leader>bd` | close editor |
| `<C-h/j/k/l>` | focus editor group left/down/up/right |
| `<leader>sv` / `<leader>sh` | split right / down |
| `<leader>sx` | close split |
| `<leader>tt` | toggle terminal |

### Standalone only — git & diffs

The full list is in `:h my-keys`. The main entry points:

| Key | Action |
| --- | --- |
| `<space>` (pause) | which-key: list `<leader>` mappings |
| `<leader>?` | which-key: mappings for this buffer |
| `]c` / `[c` | next / previous git hunk (diff change in diff mode) |
| `<leader>h…` | gitsigns hunk actions: `s` stage, `r` reset, `p` preview, `b` blame |
| `<leader>gd` / `<leader>gf` | diffview: all changes / current file |
| `<leader>gh` / `<leader>gH` | diffview: file / repo history |
| `<leader>gq` | close diffview |
| `<leader>q` / `<leader>Q` | in `nvim -d`: next file / abort `git difftool` |

From the shell: `gdf` runs `git difftool`, and `gdv` runs `git dv` (diffview).

## Notes / gotchas

- **`<S-h>` / `<S-l>`** shadow the default H/L (top/bottom of viewport). Switch
  them to `[b` / `]b` in `keymaps.lua` if you'd rather keep H/L.
- **System clipboard:** by default `y`/`p` use Neovim registers; `<leader>y`
  reaches the system clipboard. To make `y`/`p` always use the system clipboard,
  uncomment `opt.clipboard = "unnamedplus"` in `options.lua`.
- **Adding more VS Code commands:** find a command's id via the Command Palette
  (gear icon → "Copy Command ID") and bind it with
  `vim.keymap.set("n", "<lhs>", function() require("vscode").action("the.command.id") end)`.
  Use `require("vscode").call(...)` instead if you need it to run synchronously.
- **`vscode-neovim` Lua API:** `require("vscode")` (the old `vscode-neovim`
  module name is deprecated).
- **Key cheat sheet:** when you change a keymap, update `doc/my-keys.txt` too.
  After adding a new help tag there, run `:helptags ALL`.
- **diffview.nvim** has had no upstream commits since June 2024. If it breaks on
  a newer Neovim, delete `lua/plugins/diffview.lua`.
- **Icons** need a Nerd Font in the local terminal you SSH from. The remote
  machine only sends the character codes.
