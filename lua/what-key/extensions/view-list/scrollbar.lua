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

  -- Get the window's view position (topline)
  local view = vim.api.nvim_win_call(win, vim.fn.winsaveview)
  local topline = view.topline or 1

  -- Calculate scrollbar position based on window view position
  -- When viewing from line 1, scrollbar should be at position 0
  -- When viewing the last page, scrollbar should be at bottom
  local max_topline = math.max(1, content_height - visible_height + 1)
  local scroll_range = max_topline - 1  -- Range of topline movement (1 to max_topline)
  local scrollbar_range = visible_height - scrollbar_height  -- Available space for scrollbar movement

  local scroll_progress = 0
  if scroll_range > 0 then
    scroll_progress = (topline - 1) / scroll_range
  end
  local scrollbar_pos = math.floor(scroll_progress * scrollbar_range + 0.5)  -- Round to nearest

  -- Clamp to valid range
  scrollbar_pos = math.max(0, math.min(scrollbar_pos, scrollbar_range))

  -- Get window width for positioning
  local win_width = vim.api.nvim_win_get_width(win)
  local position = Config.options.window.scrollbar_position or "right"

  -- Render scrollbar
  for i = 0, visible_height - 1 do
    local is_thumb = i >= scrollbar_pos and i < scrollbar_pos + scrollbar_height

    -- Only show thumb, not track (track looks like a border when border = "none")
    if is_thumb then
      local char = "█"
      local hl = "WhatKeyScrollbarThumb"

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
end

return M
