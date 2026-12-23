-- Inline image previews via snacks.nvim (Kitty Graphics Protocol).
-- Raster images open as rendered buffers; SVG stays editable source but is
-- still previewable in the picker and in documents.

-- Keep SVG out of snacks' file-hijack autocmds (BufReadCmd/BufWriteCmd), so
-- editing an .svg works normally. `formats` still includes svg, so picker and
-- document previews continue to render it. This runs on BufReadPre, before
-- snacks' own image loader sets those autocmds up.
vim.api.nvim_create_augroup("snacks_image_svg_source", { clear = true })
vim.api.nvim_create_autocmd("BufReadPre", {
  group = "snacks_image_svg_source",
  once = true,
  callback = function()
    local image = require("snacks.image")
    image.setup() -- ensure the image autocmds exist (idempotent)

    local patterns = table.concat(vim.tbl_map(function(f)
      return "*." .. f
    end, vim.tbl_filter(function(f)
      return f ~= "svg"
    end, image.config.formats)), ",")

    for _, event in ipairs({ "BufReadCmd", "BufWriteCmd" }) do
      local ev = event
      for _, ac in ipairs(vim.api.nvim_get_autocmds({ event = ev, group = "snacks.image" })) do
        vim.api.nvim_del_autocmd(ac.id)
      end
      vim.api.nvim_create_autocmd(ev, {
        group = "snacks.image",
        pattern = patterns,
        callback = function(e)
          if ev == "BufReadCmd" then
            image.buf.attach(e.buf)
          else
            vim.bo[e.buf].modified = false
          end
        end,
      })
    end
  end,
})

return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    opts.image = vim.tbl_deep_extend("force", opts.image or {}, {
      enabled = true,
      -- Set the full list explicitly: a partial `formats` table would replace
      -- (not extend) snacks' defaults during option merging.
      formats = {
        "png",
        "jpg",
        "jpeg",
        "gif",
        "bmp",
        "webp",
        "tiff",
        "heic",
        "avif",
        "mp4",
        "mov",
        "avi",
        "mkv",
        "webm",
        "pdf",
        "icns",
        "svg",
      },
    })
    return opts
  end,
}
