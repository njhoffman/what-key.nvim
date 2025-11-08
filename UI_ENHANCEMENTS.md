# UI Enhancement Implementation Guide

This document describes the UI enhancements added to what-key.nvim and provides implementation details.

## Overview

The following UI enhancements have been implemented or configured:

1. ✅ Buffer-local key highlights
2. ✅ Panel resize configuration options
3. 🚧 Dynamic panel resizing
4. 🚧 Scrollbar functionality
5. 🚧 Improved footer display
6. 🚧 Improved header display

## 1. Buffer-Local Key Highlights

**Status:** ✅ Complete

**Changes:**
- Added `WhatKeyKeyBuffer` highlight group in `lua/what-key/colors.lua`
- Defaults to same as `WhatKeyKey` but can be customized
- Added `WhatKeyScrollbar` and `WhatKeyScrollbarThumb` for future scrollbar

**Usage:**
```lua
-- In your config, customize buffer-local key color:
vim.api.nvim_set_hl(0, "WhatKeyKeyBuffer", { link = "Special" })
-- Or set directly:
vim.api.nvim_set_hl(0, "WhatKeyKeyBuffer", { fg = "#ff9e64" })
```

**Implementation Notes:**
- To actually use this highlight, the mapper needs to be modified to check if a mapping is buffer-local
- Add logic in `lua/what-key/mapper/init.lua` in the `format_child()` function

## 2. Panel Resize Configuration

**Status:** ✅ Complete

**Configuration Added:**
```lua
window = {
  -- Panel size configuration
  panel = {
    min_width = 20,        -- minimum width of the panel
    max_width = nil,       -- maximum width (nil = use layout.width.max)
    min_height = 4,        -- minimum height of the panel
    max_height = nil,      -- maximum height (nil = use layout.height.max)
  },

  -- Animation settings
  animation = {
    enabled = false,       -- enable animations for opening/resizing
    duration = 150,        -- animation duration in ms
    easing = "linear",     -- linear, ease-in, ease-out, ease-in-out
  },

  -- Resize behavior
  resize = {
    dynamic = true,        -- resize panel when showing subsequent lists
    preserve_alignment = true, -- keep right-aligned elements aligned
  },

  -- Scrollbar configuration
  scrollbar = {
    enabled = true,        -- show scrollbar when content exceeds height
    position = "right",    -- "right" or "left"
    width = 1,             -- width of scrollbar in columns
  },
}
```

## 3. Dynamic Panel Resizing

**Status:** 🚧 In Progress

**Implementation Location:** `lua/what-key/extensions/view-list/window.lua`

**Approach:**

```lua
-- In M.show() function, calculate dynamic dimensions:
local function calculate_panel_dimensions(content_height, content_width)
  local config = Config.options.window
  local panel = config.panel
  local layout = Config.options.layout

  -- Determine dimensions based on config
  local min_w = panel.min_width or layout.width.min
  local max_w = panel.max_width or layout.width.max
  local min_h = panel.min_height or layout.height.min
  local max_h = panel.max_height or layout.height.max

  local width = math.max(min_w, math.min(content_width, max_w))
  local height = math.max(min_h, math.min(content_height, max_h))

  return width, height
end

-- Store initial dimensions for comparison
if not state.initial_dimensions and not config.resize.dynamic then
  state.initial_dimensions = { width = width, height = height }
end

-- If dynamic resize is disabled, use initial dimensions
if not config.resize.dynamic and state.initial_dimensions then
  width = state.initial_dimensions.width
  height = state.initial_dimensions.height
end
```

**Animation Implementation:**

```lua
local function animate_resize(target_width, target_height)
  local config = Config.options.window.animation
  if not config.enabled then
    vim.api.nvim_win_set_width(state.win, target_width)
    vim.api.nvim_win_set_height(state.win, target_height)
    return
  end

  local current_w = vim.api.nvim_win_get_width(state.win)
  local current_h = vim.api.nvim_win_get_height(state.win)
  local steps = math.floor(config.duration / 16) -- ~60fps

  for i = 1, steps do
    local progress = i / steps
    -- Apply easing
    if config.easing == "ease-in" then
      progress = progress * progress
    elseif config.easing == "ease-out" then
      progress = 1 - (1 - progress) * (1 - progress)
    elseif config.easing == "ease-in-out" then
      progress = progress < 0.5 and 2 * progress * progress or 1 - math.pow(-2 * progress + 2, 2) / 2
    end

    local w = math.floor(current_w + (target_width - current_w) * progress)
    local h = math.floor(current_h + (target_height - current_h) * progress)

    vim.api.nvim_win_set_width(state.win, w)
    vim.api.nvim_win_set_height(state.win, h)
    vim.cmd("redraw")
    vim.wait(16)
  end
end
```

**Alignment Preservation:**

When `resize.preserve_alignment = true` and `resize.dynamic = false`, ensure right-aligned content stays aligned:

```lua
-- In layout rendering, add padding for preserved width
local function format_line_with_padding(left_content, right_content, total_width)
  local left_w = vim.fn.strwidth(left_content)
  local right_w = vim.fn.strwidth(right_content)
  local padding = math.max(0, total_width - left_w - right_w - 2)
  return left_content .. string.rep(" ", padding) .. right_content
end
```

## 4. Scrollbar Functionality

**Status:** 🚧 Planned

**Implementation Location:** New file `lua/what-key/extensions/view-list/scrollbar.lua`

**Approach:**

```lua
local M = {}

function M.render(win, buf, content_height, visible_height)
  local config = Config.options.window.scrollbar
  if not config.enabled or content_height <= visible_height then
    return -- No scrollbar needed
  end

  local scrollbar_height = math.floor(visible_height * visible_height / content_height)
  local cursor_pos = vim.api.nvim_win_get_cursor(win)[1]
  local scrollbar_pos = math.floor((cursor_pos - 1) / content_height * visible_height)

  -- Create virtual text for scrollbar
  local ns = vim.api.nvim_create_namespace("what_key_scrollbar")
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  for i = 0, visible_height - 1 do
    local hl = "WhatKeyScrollbar"
    if i >= scrollbar_pos and i < scrollbar_pos + scrollbar_height then
      hl = "WhatKeyScrollbarThumb"
    end

    local col = config.position == "right" and vim.api.nvim_win_get_width(win) - 1 or 0
    vim.api.nvim_buf_set_extmark(buf, ns, i, col, {
      virt_text = { { "▐", hl } },
      virt_text_pos = config.position == "right" and "right_align" or "overlay",
    })
  end
end

return M
```

**Integration:**
Add call to `scrollbar.render()` in the main render function after content is displayed.

## 5. Improved Footer Display

**Status:** 🚧 Planned

**Implementation Location:** `lua/what-key/extensions/view-list/layout/init.lua`

**Requirements:**
1. Center the footer
2. Abbreviate key names to fit panel width
3. Different highlights for mode, dividers, and key names

**Approach:**

```lua
local function make_footer(vstate, win_width)
  local mode_str = string.format("(%s)", vstate.mode)
  local keys_str = vstate.keys or ""

  -- Abbreviate keys if too long
  local max_keys_width = math.floor(win_width * 0.6)
  if vim.fn.strwidth(keys_str) > max_keys_width then
    keys_str = keys_str:sub(1, max_keys_width - 1) .. "…"
  end

  -- Build footer with highlights
  local parts = {
    { mode_str, "WhatKeyMode" },
    { " | ", "WhatKeySeparator" },
    { keys_str, "WhatKeyKey" },
  }

  -- Calculate total width and center
  local content_width = 0
  for _, part in ipairs(parts) do
    content_width = content_width + vim.fn.strwidth(part[1])
  end

  local left_padding = math.floor((win_width - content_width) / 2)

  -- Build centered footer
  local footer_text = string.rep(" ", left_padding)
  local footer_hl = {}

  for _, part in ipairs(parts) do
    table.insert(footer_hl, {
      col = vim.fn.strwidth(footer_text),
      text = part[1],
      hl = part[2],
    })
    footer_text = footer_text .. part[1]
  end

  return footer_text, footer_hl
end
```

## 6. Improved Header Display

**Status:** 🚧 Planned

**Implementation Location:** `lua/what-key/extensions/view-list/layout/init.lua`

**Requirements:**
- Left: Current mode and typed keys
- Center: Current keymap name
- Right: Selection counter (e.g., "5/37")

**Approach:**

```lua
local function make_header(vstate, map_group, win_width)
  -- Left section: mode and keys
  local left = string.format("(%s) %s", vstate.mode, vstate.keys or "")

  -- Center section: keymap name
  local center = map_group.name or ""
  if vim.fn.strwidth(center) > math.floor(win_width * 0.4) then
    center = center:sub(1, math.floor(win_width * 0.4) - 1) .. "…"
  end

  -- Right section: selection counter
  local cursor_row = vim.api.nvim_win_get_cursor(state.win)[1]
  local total_items = #map_group.mappings
  local right = string.format("(%d/%d)", cursor_row, total_items)

  -- Calculate spacing
  local left_w = vim.fn.strwidth(left)
  local center_w = vim.fn.strwidth(center)
  local right_w = vim.fn.strwidth(right)

  local center_pos = math.floor((win_width - center_w) / 2)
  local space_left = math.max(1, center_pos - left_w)
  local space_right = math.max(1, win_width - center_pos - center_w - right_w)

  -- Build header
  local header = left .. string.rep(" ", space_left) .. center .. string.rep(" ", space_right) .. right

  -- Highlight groups
  local hl = {
    { start = 0, finish = left_w, hl_group = "WhatKeyMode" },
    { start = center_pos, finish = center_pos + center_w, hl_group = "WhatKeyGroup" },
    { start = win_width - right_w, finish = win_width, hl_group = "WhatKeyValue" },
  }

  return header, hl
end
```

## Testing

Add tests for UI components:

```lua
-- tests/ui_spec.lua
describe("UI enhancements", function()
  it("should calculate panel dimensions correctly", function()
    -- Test dimension calculation
  end)

  it("should abbreviate long key sequences", function()
    local result = abbreviate_keys("<leader>foobar", 10)
    assert.equal("<leader>f…", result)
  end)

  it("should center footer text", function()
    -- Test centering logic
  end)
end)
```

## Future Enhancements

1. **Smooth scrolling:** Implement smooth scroll animations
2. **Custom scrollbar characters:** Allow users to customize scrollbar appearance
3. **Minimap mode:** Show overview of all mappings
4. **Search/filter:** Add live filtering of displayed mappings
5. **Themes:** Pre-defined color schemes for highlights

## Migration Guide

For users upgrading from previous versions:

```lua
-- Old config:
layout = {
  width = { min = 20, max = 50 },
  height = { min = 4, max = 25 },
}

-- New config (backward compatible):
window = {
  panel = {
    min_width = 20,
    max_width = 50,
    min_height = 4,
    max_height = 25,
  },
  resize = {
    dynamic = true, -- NEW: control resizing behavior
  },
  animation = {
    enabled = false, -- NEW: enable animations
  },
}

-- Old layout settings still work for backward compatibility
```

## Implementation Checklist

- [x] Add buffer-local key highlight group
- [x] Add scrollbar highlight groups
- [x] Add panel resize configuration options
- [x] Add animation configuration
- [x] Add resize behavior configuration
- [x] Add scrollbar configuration
- [ ] Implement dynamic panel resizing logic
- [ ] Implement animation functions
- [ ] Implement scrollbar rendering
- [ ] Implement footer improvements (centering, abbreviation, highlights)
- [ ] Implement header improvements (mode, keys, counter)
- [ ] Add tests for UI components
- [ ] Update documentation
- [ ] Add user examples

## Performance Considerations

- Animations use `vim.wait()` which blocks - consider using timers for smoother experience
- Scrollbar uses extmarks which are efficient but add overhead - only render when needed
- Footer/header calculations happen on every update - cache results when possible
- Right-align padding recalculation should be throttled for large content changes
