-- Use fish for snacks terminals (<C-/>, <leader>ft, the opencode pane).
-- Neovim's internal shell (&shell) stays bash, so :!, system(), formatters, etc.
-- keep working with the POSIX shell they expect. Only interactive panes change.
return {
  {
    "snacks.nvim",
    opts = {
      terminal = {
        shell = "fish",
      },
    },
  },
}
