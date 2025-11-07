local Config = require("what-key.config")
local Mapper = require("what-key.mapper")
local Logger = require("what-key.logger")

local state = require("what-key.extensions.view-list.state")

---Abbreviate a string to fit within max_width
---@param str string
---@param max_width number
---@return string
local function abbreviate(str, max_width)
  if vim.fn.strwidth(str) <= max_width then
    return str
  end
  return str:sub(1, max_width - 1) .. Config.options.icons.ellipsis
end

local render_breadcrumbs = function(self)
  if not self.results.mapping then
    -- Logger.debug('No mapping found for breadcrumbs: ' .. vim.inspect(self.results))
    return
  end

  local win_width = vim.api.nvim_win_get_width(state.win)

  local prefix_i = self.results.prefix_i
  local mode = self.results.mode
  local buf_path = Mapper.get_tree(mode, self.results.buf).tree:path(prefix_i)
  local path = Mapper.get_tree(mode).tree:path(prefix_i)
  local len = #self.results.mapping.keys.notation

  -- Build footer parts with separate highlights for mode, dividers, and keys
  local cmd_line = { { "(" .. mode .. ") ", "WhatKeyMode" } }

  for i = 1, len, 1 do
    local node = buf_path[i]
    if not (node and node.mapping and node.mapping.label) then
      node = path[i]
    end
    local step = self.mapping.keys.notation[i]
    if node and node.mapping and node.mapping.label then
      step = Config.options.icons.group .. node.mapping.label
    end

    if Config.options.key_labels[step] then
      step = Config.options.key_labels[step]
    end

    -- Use WhatKeyKey highlight for individual keys
    table.insert(cmd_line, { step, "WhatKeyKey" })
    if i ~= #self.mapping.keys.notation then
      table.insert(cmd_line, { " " .. Config.options.icons.breadcrumb .. " ", "WhatKeySeparator" })
    end
  end

  -- Calculate total width and abbreviate if needed
  local total_width = 0
  for _, part in ipairs(cmd_line) do
    total_width = total_width + vim.fn.strwidth(part[1])
  end

  -- Abbreviate if content is too wide (leave 10 chars margin)
  local max_content_width = win_width - 10
  if total_width > max_content_width then
    -- Abbreviate the key names
    local budget = max_content_width
    for i, part in ipairs(cmd_line) do
      local width = vim.fn.strwidth(part[1])
      if part[2] == "WhatKeyKey" and width > 10 then
        local new_width = math.max(8, math.floor(budget / #cmd_line))
        part[1] = abbreviate(part[1], new_width)
      end
      budget = budget - vim.fn.strwidth(part[1])
    end
  end

  -- Recalculate total width after abbreviation
  total_width = 0
  for _, part in ipairs(cmd_line) do
    total_width = total_width + vim.fn.strwidth(part[1])
  end

  -- Center the footer content
  local left_padding = math.max(0, math.floor((win_width - total_width) / 2))

  if vim.o.cmdheight > 0 then
    vim.api.nvim_echo(cmd_line, false, {})
    vim.cmd([[redraw]])
  end

  -- Render with centering
  local col = left_padding + 1
  for _, text in ipairs(cmd_line) do
    self.breadcrumbs:set(1, col, text[1], text[2] and text[2]:gsub("WhatKey", "") or nil)
    col = col + vim.fn.strwidth(text[1])
  end

  if type(Config.options.user_hooks.breadcrumbs) == "function" then
    self.breadcrumbs = Config.options.user_hooks.breadcrumbs(self.breadcrumbs, cmd_line, self.results)
  end
  return self.breadcrumbs
end

return render_breadcrumbs
