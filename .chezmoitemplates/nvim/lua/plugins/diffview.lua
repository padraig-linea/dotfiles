-- diffview.nvim — review all git changes in one tab: a file panel plus a
-- side-by-side diff, file history, and a 3-way merge view.
--
-- Note: upstream has had no commits since June 2024. If it breaks on a newer
-- Neovim, delete this file.
--
-- Standalone Neovim only: under vscode-neovim, VS Code owns diffs.
--
-- Cheat sheet:
--   <leader>gd   open diff of uncommitted changes   (:DiffviewOpen)
--   <leader>gf   same, current file only            (:DiffviewOpen -- %)
--   <leader>gh   history of the current file        (:DiffviewFileHistory %)
--   <leader>gH   history of the whole repo          (:DiffviewFileHistory)
--   <leader>gq   close diffview                     (:DiffviewClose)
--   :DiffviewOpen main...HEAD   everything this branch changed since main
--
-- Inside diffview:
--   <Tab> / <S-Tab>   next / previous file
--   -                 stage / unstage the file under the cursor (file panel)
--   g?                help for all diffview keys

return {
  "sindrets/diffview.nvim",
  cond = not vim.g.vscode,
  cmd = {
    "DiffviewOpen",
    "DiffviewClose",
    "DiffviewToggleFiles",
    "DiffviewFocusFiles",
    "DiffviewRefresh",
    "DiffviewFileHistory",
  },
  keys = {
    { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Diffview: uncommitted changes" },
    { "<leader>gf", "<cmd>DiffviewOpen -- %<CR>", desc = "Diffview: current file" },
    { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Diffview: file history" },
    { "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Diffview: repo history" },
    { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Diffview: close" },
  },
  -- Defaults: Nerd Font file/folder icons via nvim-web-devicons (devicons.lua).
  opts = {},
}
