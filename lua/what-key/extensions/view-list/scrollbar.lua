local Config = require("what-key.config")

local M = {}

--[[
SCROLLBAR BEHAVIOR AND TESTING:

The scrollbar tracks the cursor position relative to the FULL list, not just the visible window.

Expected behavior:
1. Thumb size: Represents the ratio of visible lines to total lines
   - Formula: thumb_height = floor(visible_height * visible_height / content_height)
   - Example: 10 visible, 100 total → thumb = floor(10 * 10 / 100) = 1 line

2. Thumb position: Based on cursor position in full list
   - When cursor at line 1: thumb at top (position 0)
   - When cursor at line N (last): thumb at bottom (position = visible_height - thumb_height)
   - Formula: progress = (cursor_pos - 1) / (content_height - 1)
             position = floor(progress * (visible_height - thumb_height) + 0.5)

HOW TO TEST:
1. Open a what-key menu with many items (>20 items, >10 visible lines)
2. Move cursor to first item (line 1)
   - Scrollbar thumb should be at the top
3. Move cursor to last item (line N)
   - Scrollbar thumb should be at the bottom
4. Move cursor to middle item (line N/2)
   - Scrollbar thumb should be roughly in the middle

Debug: To see scrollbar calculations, add this before line "for i = 0":
  print(string.format("Scrollbar: cursor=%d/%d, thumb_size=%d, thumb_pos=%d/%d",
    cursor_pos, content_height, scrollbar_height, scrollbar_pos, scrollbar_range))
--]]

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

  -- Calculate scrollbar dimensions (thumb size based on visible/total ratio)
  local scrollbar_height = math.max(1, math.floor(visible_height * visible_height / content_height))

  -- Get cursor position in the full list context
  local cursor_pos = vim.api.nvim_win_get_cursor(win)[1]

  -- Calculate scrollbar position based on cursor position in full list
  -- cursor_pos ranges from 1 to content_height
  -- scrollbar_pos ranges from 0 to (visible_height - scrollbar_height)
  local scroll_progress = 0
  if content_height > 1 then
    -- When cursor is at line 1: progress = 0
    -- When cursor is at last line: progress = 1
    scroll_progress = (cursor_pos - 1) / (content_height - 1)
  end

  local scrollbar_range = visible_height - scrollbar_height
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
