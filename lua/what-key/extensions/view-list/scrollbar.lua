local Config = require("what-key.config")

local M = {}

---@param win number Window handle
---@param buf number Buffer handle
---@param content_height number Total number of lines in content
function M.render(win, buf, content_height)
  local ns = vim.api.nvim_create_namespace("what_key_scrollbar")

  -- Clear previous scrollbar
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  if not Config.options.window.scrollbar_enabled then
    return
  end

  local visible_height = vim.api.nvim_win_get_height(win)

  -- No scrollbar needed if content fits
  if content_height <= visible_height then
    return
  end

  -- Calculate scrollbar dimensions
  local scrollbar_height = math.max(1, math.floor(visible_height * visible_height / content_height))
  local cursor_pos = vim.api.nvim_win_get_cursor(win)[1]

  -- Calculate scrollbar position
  local max_scroll = content_height - visible_height
  local scroll_progress = math.min(1, (cursor_pos - 1) / max_scroll)
  local scrollbar_pos = math.floor(scroll_progress * (visible_height - scrollbar_height))

  -- Get window width for positioning
  local win_width = vim.api.nvim_win_get_width(win)
  local position = Config.options.window.scrollbar_position or "right"

  -- Render scrollbar
  for i = 0, visible_height - 1 do
    local is_thumb = i >= scrollbar_pos and i < scrollbar_pos + scrollbar_height
    local hl = is_thumb and "WhatKeyScrollbarThumb" or "WhatKeyScrollbar"
    local char = is_thumb and "█" or "│"

    if position == "right" then
      -- Right-aligned scrollbar using virtual text
      vim.api.nvim_buf_set_extmark(buf, ns, i, 0, {
        virt_text = { { char, hl } },
        virt_text_pos = "right_align",
        priority = 100,
      })
    else
      -- Left-aligned scrollbar
      vim.api.nvim_buf_set_extmark(buf, ns, i, 0, {
        virt_text = { { char, hl } },
        virt_text_pos = "overlay",
        priority = 100,
      })
    end
  end
end

return M
