-- nvim-web-devicons — Nerd Font file-type icons, used by which-key and diffview.
--
-- Needs a Nerd Font in the terminal you SSH from (the local terminal draws the
-- glyphs, not this machine). Loaded on demand when a plugin requires it.
--
-- Standalone Neovim only: under vscode-neovim, VS Code owns the UI.

return {
  "nvim-tree/nvim-web-devicons",
  cond = not vim.g.vscode,
  lazy = true,
  opts = {},
}
