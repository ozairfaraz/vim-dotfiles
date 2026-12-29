-- opencode.nvim v2: bridges Neovim and the OpenCode v2 TUI via mentions and quickfix.
-- Requires Neovim >= 0.12, opencode CLI v2+, and curl.
-- Prompting now lives in the TUI: <leader>aa/ab mention a location into it.
local opencode_cmd = "opencode"
-- Pin cwd so snacks.terminal tid is stable (otherwise `cwd = vim.fn.getcwd(0)` per-window creates duplicate terms)
local _opencode_cwd = vim.uv.cwd()
---@type snacks.terminal.Opts
local opencode_term_opts = {
  win = { position = "right", enter = true },
  cwd = _opencode_cwd,
}

local function opencode_toggle()
  local snacks_terminal = require("snacks.terminal")
  local terminal = snacks_terminal.toggle(opencode_cmd, opencode_term_opts)
  if terminal and terminal.buf and not vim.b[terminal.buf]._opencode_autoinsert then
    vim.b[terminal.buf]._opencode_autoinsert = true
    vim.api.nvim_create_autocmd("WinEnter", {
      buffer = terminal.buf,
      callback = function()
        if vim.bo.buftype == "terminal" and not vim.api.nvim_get_mode().mode:match("^t") then
          vim.schedule(function()
            if vim.bo.buftype == "terminal" then
              vim.cmd("startinsert")
            end
          end)
        end
      end,
    })
  end
end

local function ensure_tui()
  local term = require("snacks.terminal").get(opencode_cmd, opencode_term_opts)
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == term.buf then return term end
  end
  term:show()
  return term
end

---Mention a file or line range in the OpenCode TUI.
---@param buf integer
---@param from? integer 1-based start line
---@param to? integer 1-based end line
local function mention_buffer(buf, from, to)
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" or vim.bo[buf].buftype ~= "" then
    vim.notify("Current buffer is not a file.", vim.log.levels.ERROR, { title = "opencode" })
    return
  end
  -- v2 mentions read from disk, so save unsaved edits first.
  if vim.bo[buf].modified and vim.bo[buf].modifiable then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent! write")
    end)
  end

  ensure_tui()

  -- Wait for the TUI's editor connection instead of spamming error notifications
  -- when the terminal was just launched.
  local attempts = 0
  local function send()
    attempts = attempts + 1
    if require("opencode.editor").has_client() then
      require("opencode").mention(path, from, to)
      return
    end
    if attempts < 20 then
      vim.defer_fn(send, 500)
    else
      vim.notify(
        "OpenCode is not connected to this editor yet. Start `opencode` in this project.",
        vim.log.levels.ERROR,
        { title = "opencode" }
      )
    end
  end
  vim.defer_fn(send, 200)
end

return {
  {
    "nickjvandyke/opencode.nvim",
    event = "VeryLazy",
    init = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {}
    end,
    keys = {
      { "<leader>ao", opencode_toggle, desc = "Toggle OpenCode pane", mode = { "n", "t" } },
      {
        "<leader>aa",
        function()
          local buf = vim.api.nvim_get_current_buf()
          local from, to
          if vim.fn.mode():match("[vV\22]") then
            local s = vim.api.nvim_buf_get_mark(buf, "<")
            local e = vim.api.nvim_buf_get_mark(buf, ">")
            from, to = s[1], e[1]
          else
            local lnum = vim.api.nvim_win_get_cursor(0)[1]
            from, to = lnum, lnum
          end
          mention_buffer(buf, from, to)
        end,
        desc = "Mention selection/line to OpenCode",
        mode = { "n", "x" },
      },
      {
        "<leader>ab",
        function() mention_buffer(vim.api.nvim_get_current_buf()) end,
        desc = "Mention buffer to OpenCode",
        mode = { "n", "x" },
      },
      {
        "go",
        function() return require("opencode").operator() end,
        desc = "Mention motion to OpenCode",
        expr = true,
        mode = { "n", "x" },
      },
      {
        "goo",
        function() return require("opencode").operator() .. "_" end,
        desc = "Mention line to OpenCode",
        expr = true,
      },
    },
  },
}
