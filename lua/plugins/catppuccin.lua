return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true,
      float = {
        transparent = true,
      },
      highlight_overrides = {
        all = function(c)
          return {
            BlinkCmpDoc = { fg = c.text, bg = c.mantle },
            BlinkCmpDocBorder = { fg = c.surface2, bg = c.mantle },
            BlinkCmpDocSeparator = { fg = c.surface1, bg = c.mantle },
          }
        end,
      },
      integrations = {
        cmp = true,
        gitsigns = true,
        nvimtree = true,
        telescope = true,
        notify = true,
        mini = true,
        blink_cmp = true,
        which_key = true,
        snacks = true,
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("catppuccin").load()
      end,
    },
  },
}
