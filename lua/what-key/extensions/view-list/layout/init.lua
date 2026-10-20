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
  local border_width = has_border and 2 or 0 -- Left and right border characters

  -- Calculate usable width for title
  -- If border: win_width - 2 (for border chars) - 2 (padding for alignment)
  -- No border: win_width - 1 (for scrollbar padding)
  local usable_width = win_width - border_width - 2

  -- Left section: mode with dashes (e.g., "─(n)──────────")
  local mode_str = string.format("(%s)", view_state.mode or "n")
  local keys_str = view_state.keys or ""

  -- Center section: keymap name (blank if no keys pressed yet)
  local center = ""
  if keys_str and keys_str ~= "" then
    center = self.results.mapping and self.results.mapping.label or ""
  end
  -- Abbreviate if too long (max 40% of usable width)
  local max_center_width = math.floor(usable_width * 0.4)
  if vim.fn.strwidth(center) > max_center_width then
    center = center:sub(1, max_center_width - 1) .. (Config.options.icons.ellipsis or "…")
  end

  -- Right section: just selection counter (no mode)
  local cursor_row = 1
  if state_module.win and vim.api.nvim_win_is_valid(state_module.win) then
    cursor_row = vim.api.nvim_win_get_cursor(state_module.win)[1]
  end
  local total_items = #self.items
  local right = string.format("(%d/%d)", cursor_row, total_items)

  -- Calculate widths
  local mode_w = vim.fn.strwidth(mode_str)
  local center_w = vim.fn.strwidth(center)
  local right_w = vim.fn.strwidth(right)

  -- Build title line with border dashes: ─(n)──────── center ────────(5/155)
  local title_line = ""

  if center_w > 0 then
    -- When center has content, add spaces around it
    -- Pattern: ─(n)────── <space> center <space> ────(5/155)
    local center_with_spaces = " " .. center .. " "
    local center_total_w = vim.fn.strwidth(center_with_spaces)

    -- Calculate ideal center position
    local ideal_center_start = math.floor((usable_width - center_total_w) / 2)

    -- Left dashes: ─(n)──────
    local left_dash_count = ideal_center_start - 1 - mode_w -- -1 for leading dash
    if left_dash_count < 0 then
      left_dash_count = 0
    end
    title_line = "─" .. mode_str .. string.rep("─", left_dash_count)

    -- Center with spaces
    title_line = title_line .. center_with_spaces

    -- Right dashes: ────(5/155)
    local current_w = vim.fn.strwidth(title_line)
    local right_dash_count = usable_width - current_w - right_w
    if right_dash_count < 0 then
      right_dash_count = 0
    end
    title_line = title_line .. string.rep("─", right_dash_count) .. right
  else
    -- No center content: ─(n)─────────────────(5/155)
    local left_part = "─" .. mode_str
    local left_w = vim.fn.strwidth(left_part)
    local dash_count = usable_width - left_w - right_w
    if dash_count < 0 then
      dash_count = 0
    end
    title_line = left_part .. string.rep("─", dash_count) .. right
  end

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
