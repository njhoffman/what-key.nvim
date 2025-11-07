local state = require("what-key.keys.state")

local M = {}

function M.map(mode, prefix_n, cmd, buf, opts)
  local other = vim.api.nvim_buf_call(buf or 0, function()
    -- Use modern vim.keymap.get() if available (Neovim 0.9+), fallback to vim.fn.maparg
    local ok, keymaps = pcall(vim.keymap.get, mode, { buffer = buf or 0 })
    if ok then
      for _, keymap in ipairs(keymaps) do
        if keymap.lhs == prefix_n and keymap.rhs ~= cmd then
          return keymap
        end
      end
      return nil
    else
      -- Fallback for older Neovim versions
      local ret = vim.fn.maparg(prefix_n, mode, false, true)
      ---@diagnostic disable-next-line: undefined-field
      return ret and ret.lhs and ret.rhs and ret.rhs ~= cmd and ret or nil
    end
  end)
  if other then
    table.insert(state.duplicates, { mode = mode, prefix = prefix_n, cmd = cmd, buf = buf, other = other })
  end
  -- Use modern vim.keymap.set() API
  if buf ~= nil then
    pcall(vim.keymap.set, mode, prefix_n, cmd, vim.tbl_extend("force", opts or {}, { buffer = buf }))
  else
    pcall(vim.keymap.set, mode, prefix_n, cmd, opts or {})
  end
end

return M
