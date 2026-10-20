local Config = require("what-key.config")
local view_utils = require("what-key.extensions.view-list.utils")
local state = require("what-key.extensions.view-list.state")

local function highlight(buf, ns, hl_group, line, col_start, col_end)
  vim.api.nvim_buf_set_extmark(buf, ns, line, col_start, {
    end_col = col_end,
    hl_group = hl_group,
  })
end

local animate_height = function(win, height)
  local current_height = vim.api.nvim_win_get_height(win)
  if height > current_height then
    for i = current_height, height, 1 do
      vim.api.nvim_win_set_height(win, i)
      vim.cmd("redraw")
      vim.wait(1)
    end
  else
    for i = current_height, height, -1 do
      vim.api.nvim_win_set_height(win, i)
      vim.cmd("redraw")
      vim.wait(1)
    end
  end
  -- vim.api.nvim_win_set_height(state.win, height)
end

----@param text Text
local function render_list(text)
  local bounds = view_utils.get_bounds()
  local view = vim.api.nvim_win_call(state.win, vim.fn.winsaveview)
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, text.lines)
  local height = #text.lines
  if height > bounds.height.max then
    height = bounds.height.max
  end

  animate_height(state.win, height)

  -- Resize window width if resize_dynamic is enabled
  if Config.options.window.resize_dynamic and text.dimensions then
    local needed_width = text.dimensions.needed_width
    -- Apply bounds from layout config
    if needed_width < bounds.width.min then
      needed_width = bounds.width.min
    end
    if needed_width > bounds.width.max then
      needed_width = bounds.width.max
    end

    -- Update window width
    vim.api.nvim_win_set_width(state.win, needed_width)
  end

  if view_utils.is_valid(state.buf, state.win) then
    vim.api.nvim_buf_clear_namespace(state.buf, Config.namespace, 0, -1)
  end
  for _, data in ipairs(text.hl) do
    highlight(state.buf, Config.namespace, data.group, data.line, data.from, data.to)
  end

  -- Render scrollbar if needed
  local scrollbar = require("what-key.extensions.view-list.scrollbar")
  scrollbar.render(state.win, state.buf, #text.lines)

  -- require("scrollview").refresh()

  -- vim.api.nvim_win_call(state.win, function()
  --   vim.fn.winrestview(view)
  -- end)
end

local function render_footer(breadcrumbs)
  if breadcrumbs and breadcrumbs.lines and breadcrumbs.lines[1] then
    vim.api.nvim_win_set_config(state.win, {
      footer = breadcrumbs.lines[1],
      footer_pos = "left", -- Left-aligned since content is manually centered in breadcrumbs.lua
    })
  end
end

local function render_title(title)
  if title and title.lines and title.lines[1] then
    vim.api.nvim_win_set_config(state.win, {
      title = { { title.lines[1], "WhatKeyFloatTitle" } },
      title_pos = "left", -- Left-aligned since we manually center content within the string
    })
  end
end

local window = require("what-key.extensions.view-list.window")
local Layout = require("what-key.extensions.view-list.layout")

-- Update header and scrollbar (called on scroll)
local function update_on_scroll()
  if not state.layout or not view_utils.is_valid(state.buf, state.win) then
    return
  end

  -- Update header with current cursor position
  render_title(state.layout:make_title())

  -- Update scrollbar
  local scrollbar = require("what-key.extensions.view-list.scrollbar")
  scrollbar.render(state.win, state.buf, state.content_height)
end

local render = function(vstate, opts, map_group)
  if view_utils.is_enabled(vstate.parent_buf) then
    if not view_utils.is_valid(state.buf, state.win) then
      opts._load_window = true
      window.show()
    end

    local layout = Layout:new(map_group)
    -- Store layout and content height for scroll updates
    state.layout = layout

    local list_text = layout:make_list()
    state.content_height = #list_text.lines

    render_list(list_text)
    render_footer(layout:make_breadcrumbs())
    render_title(layout:make_title())
    --   M.show_debug()
  end
end

return { render = render, update_on_scroll = update_on_scroll }
