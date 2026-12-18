-- github-nvim-theme — GitHub light colorscheme for standalone Neovim.
--
-- Applies everywhere outside VS Code (diffview, git difftool / nvimdiff,
-- normal editing). diffview has no theme of its own; it uses the colorscheme's
-- Diff* highlights, which this theme styles like GitHub's light diff view.
--
-- Note: upstream has had no commits since December 2024. To go back to
-- Neovim's built-in theme, delete this file.
--
-- Standalone Neovim only: under vscode-neovim, VS Code owns the colours.

return {
  "projekt0n/github-nvim-theme",
  name = "github-theme",
  cond = not vim.g.vscode,
  lazy = false,    -- the colorscheme must load at startup
  priority = 1000, -- before other plugins, so they pick up its highlights
  config = function()
    require("github-theme").setup({})
    vim.cmd.colorscheme("github_light")
  end,
}
