-- Diff mode tweaks for standalone Neovim (git difftool runs `nvim -d`).
--
-- Neovim 0.12 already defaults diffopt to
-- internal,filler,closeoff,indent-heuristic,inline:char,linematch:40,
-- so this file only adds on top of that. VS Code owns diffs under
-- vscode-neovim, so everything here is skipped there.

if vim.g.vscode then
  return
end

-- Histogram usually produces cleaner hunks for code than the default Myers.
vim.opt.diffopt:append("algorithm:histogram")

-- Draw deleted-line filler as diagonal hatching instead of "-".
vim.opt.fillchars:append({ diff = "╱" })

-- Only when launched as a diff (e.g. by git difftool / nvimdiff).
if vim.tbl_contains(vim.v.argv, "-d") then
  local map = vim.keymap.set

  -- With difftool.trustExitCode = true, :cqa stops git difftool entirely.
  map("n", "<leader>q", "<cmd>qa<CR>", { desc = "Diff: next file" })
  map("n", "<leader>Q", "<cmd>cqa<CR>", { desc = "Diff: abort difftool" })

  -- Absolute numbers are easier to compare across the two panes.
  vim.opt.relativenumber = false
end
