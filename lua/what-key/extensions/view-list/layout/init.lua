local Text = require("what-key.text")

---@class Layout
---@field mapping Mapping
---@field items VisualMapping[]
---@field options Options
---@field text Text
---@field breadcrumbs Text
---@field title Text
---@field results MappingGroup
local Layout = {}
Layout.__index = Layout

---@param map_group MappingGroup
---@param options? Options
function Layout:new(map_group, options)
  local this = {
    results = map_group,
    mapping = map_group.mapping,
    items = map_group.children,
    text = Text:new(),
    breadcrumbs = Text:new(),
    title = Text:new(),
  }
  setmetatable(this, self)
  return this
end

function Layout:max_width(key)
  local max = 0
  for _, item in pairs(self.items) do
    if item[key] and Text.len(item[key]) > max then
      max = Text.len(item[key])
    end
  end
  return max
end

function Layout:make_title()
  local state_module = require("what-key.extensions.view-list.state")
  local view_state = require("what-key.view.state")
  local Config = require("what-key.config")

  -- Get window width for layout
  local win_width = vim.api.nvim_win_get_width(state_module.win)

  -- Reserve space for scrollbar padding on the right (1 char)
  local usable_width = win_width - 1

  -- Left section: mode and keys
  local mode_str = string.format("(%s)", view_state.mode or "n")
  local keys_str = view_state.keys or ""
  local left = mode_str .. " " .. keys_str

  -- Center section: keymap name
  local center = self.results.mapping and self.results.mapping.label or ""
  -- Abbreviate if too long (max 40% of usable width)
  local max_center_width = math.floor(usable_width * 0.4)
  if vim.fn.strwidth(center) > max_center_width then
    center = center:sub(1, max_center_width - 1) .. (Config.options.icons.ellipsis or "…")
  end

  -- Right section: selection counter
  local cursor_row = 1
  if state_module.win and vim.api.nvim_win_is_valid(state_module.win) then
    cursor_row = vim.api.nvim_win_get_cursor(state_module.win)[1]
  end
  local total_items = #self.items
  local right = string.format("(%d/%d)", cursor_row, total_items)

  -- Calculate widths
  local left_w = vim.fn.strwidth(left)
  local center_w = vim.fn.strwidth(center)
  local right_w = vim.fn.strwidth(right)

  -- Calculate positions to ensure no gaps
  -- Center position tries to center the center text, but not before left section
  local center_start = math.max(left_w + 1, math.floor((usable_width - center_w) / 2))
  local right_start = usable_width - right_w

  -- Build title line ensuring continuous border
  local title_line = left
  -- Add spacing from left to center
  local space_to_center = center_start - left_w
  if space_to_center > 0 then
    title_line = title_line .. string.rep(" ", space_to_center)
  end
  title_line = title_line .. center
  -- Add spacing from center to right
  local space_to_right = right_start - center_start - center_w
  if space_to_right > 0 then
    title_line = title_line .. string.rep(" ", space_to_right)
  end
  title_line = title_line .. right
  -- Add final padding for scrollbar
  title_line = title_line .. " "

  -- Set as single line (window titles don't support highlights)
  self.title:set(1, 1, title_line, "Mode")

  return self.title
end

function Layout:make_list()
  return require("what-key.extensions.view-list.layout.list")(self)
end

function Layout:make_breadcrumbs(history)
  return require("what-key.extensions.view-list.layout.breadcrumbs")(self)
end

return Layout
