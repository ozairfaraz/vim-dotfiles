-- jj to escape insert mode with its own timeout, independent of vim.opt.timeoutlen.
-- This keeps every other mapping (leader combos, completion, etc.) snappy.
return {
  "max397574/better-escape.nvim",
  event = "InsertEnter",
  config = function()
    require("better_escape").setup({
      timeout = 200, -- ms allowed between the two j presses
      default_mappings = false, -- only map jj, not jk / cmdline / terminal etc.
      mappings = {
        i = {
          j = {
            j = "<Esc>",
          },
        },
      },
    })
  end,
}
