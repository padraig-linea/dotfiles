-- which-key.nvim — pop-up that lists the keys you can press next.
--
-- Press <leader> (space) and pause: a pop-up lists every mapping under it,
-- using each mapping's `desc`. Works for any prefix (g, z, ], [, ...).
--
--   <leader>?   show all mappings for the current buffer
--
-- Standalone Neovim only: under vscode-neovim, VS Code owns the UI.

return {
  "folke/which-key.nvim",
  cond = not vim.g.vscode,
  event = "VeryLazy",
  opts = {
    -- Mapping icons come from nvim-web-devicons (see devicons.lua).
    -- Group names for prefixes that have several mappings under them.
    spec = {
      { "<leader>g", group = "git (diffview)" },
      { "<leader>h", group = "hunk (git)" },
      { "<leader>t", group = "toggle" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer keymaps (which-key)",
    },
  },
}
