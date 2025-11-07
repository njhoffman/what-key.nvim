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

  -- Check if window has a border (title rendered in border, so width is reduced)
  local has_border = Config.options.window.border ~= "none"
  local border_width = has_border and 2 or 0  -- Left and right border characters

  -- Calculate usable width for title
  -- If border: win_width - 2 (for border chars) - 2 (padding for alignment)
  -- No border: win_width - 1 (for scrollbar padding)
  local usable_width = win_width - border_width - 2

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

  -- Build title line ensuring it fills exactly win_width
  local title_line = left

  -- Calculate ideal center position (centered in usable width)
  local ideal_center_start = math.floor((usable_width - center_w) / 2)
  -- But don't overlap with left section
  local center_start = math.max(left_w + 1, ideal_center_start)

  -- Add spacing from left to center
  local space_to_center = center_start - left_w
  title_line = title_line .. string.rep(" ", space_to_center)
  title_line = title_line .. center

  -- Calculate remaining space and ensure we fill to usable_width
  local current_width = vim.fn.strwidth(title_line)
  local remaining = usable_width - current_width - right_w

  -- Ensure remaining space is non-negative
  if remaining < 0 then
    -- Title is too long, need to abbreviate center more
    local needed_reduction = -remaining
    local new_center_width = center_w - needed_reduction - 1  -- -1 for ellipsis
    center = vim.fn.strcharpart(center, 0, new_center_width) .. (Config.options.icons.ellipsis or "…")
    center_w = vim.fn.strwidth(center)
    -- Recalculate
    title_line = left .. string.rep(" ", space_to_center) .. center
    current_width = vim.fn.strwidth(title_line)
    remaining = usable_width - current_width - right_w
  end

  -- Add spacing from center to right
  title_line = title_line .. string.rep(" ", math.max(0, remaining))
  title_line = title_line .. right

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
