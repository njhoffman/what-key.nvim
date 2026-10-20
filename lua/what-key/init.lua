local Keys = require("what-key.keys")
local Logger = require("what-key.logger")
local state = require("what-key.state")
local start_cmds = require("what-key.start")
local aucommands = require("what-key.aucommands")

---@class WhatKey
local M = {}
M.start = start_cmds.start
M.start_command = start_cmds.start_command
M.toggle_background = start_cmds.toggle_background

local function schedule_load()
  if state.scheduled then
    return
  end
  state.scheduled = true
  if vim.v.vim_did_enter == 0 then
    aucommands.schedule_load()
  else
    M.load()
  end
end

---@param options? Options
function M.setup(options)
  if not state.disabled then
    require("what-key.config").setup(options)
    schedule_load()
  end
end

-- Defer registering keymaps until VimEnter
function M.register(mappings, opts)
  -- -- Fixes a bug, where the WhatKey window doesn’t show up in the visual mode.
  --     -- The open bug in question: https://github.com/folke/What-key.nvim/issues/458.
  --     if mode == "v" or mode == "x" then
  --       vim.keymap.set(mode, keymap, "<cmd>WhatKey " .. keymap .. " " .. mode .. "<cr>")
  --     end
  if not opts or type(opts.mode) == "nil" then
    for _, mapping in pairs(mappings) do
      if type(mapping.mode) ~= "string" then
        Logger.info("No mode passed to register: " .. vim.inspect(mapping, opts))
      else
        table.insert(state.queue, { mapping, opts })
      end
    end
  else
    local modes = type(opts.mode) == "string" and { opts.mode } or opts.mode
    for _, mode in pairs(modes) do
      table.insert(state.queue, { mappings, vim.tbl_extend("force", opts, { mode = mode }) })
    end
  end
  schedule_load()
  -- migrate to v2
  -- if opts then
  --   for k, v in pairs(opts) do
  --     mappings[k] = v
  --   end
  -- end
  --
  -- M.add(mappings, { version = 1 })
end

-- v2 spec fields passed through to the v1 register format
local v2_fields = {
  "buffer",
  "cond",
  "expr",
  "noremap",
  "nowait",
  "plugin",
  "preset",
  "remap",
  "replace_keycodes",
  "script",
  "silent",
  "unique",
}

--- Add mappings to What-key using the v2 list spec
--- add({ { "<leader>f", group = "file" }, { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find File" } })
---@param mappings wk.Spec
---@param opts? wk.Parse
function M.add(mappings, opts)
  opts = opts or {}
  for _, mapping in ipairs(mappings) do
    local lhs = mapping[1]
    local rhs = mapping[2]
    local desc = type(mapping.desc) == "function" and mapping.desc() or mapping.desc
    local icon = mapping.icon
    if type(icon) == "function" then
      icon = icon()
    end
    if type(icon) == "table" then
      icon = icon.icon
    end

    local spec = {}
    if mapping.group then
      spec.name = type(mapping.group) == "function" and mapping.group() or mapping.group
    end
    if rhs ~= nil then
      spec[1] = rhs
      spec[2] = desc or ""
    elseif desc then
      spec[1] = desc
    end
    spec.icon = icon
    for _, field in ipairs(v2_fields) do
      if mapping[field] ~= nil then
        spec[field] = mapping[field]
      end
    end

    if type(lhs) ~= "string" then
      Logger.info("Invalid lhs passed to add: " .. vim.inspect(mapping))
    elseif rhs == nil and not desc and not spec.name then
      Logger.info("Nothing to register for " .. lhs .. ": " .. vim.inspect(mapping))
    else
      M.register({ [lhs] = spec }, { mode = mapping.mode or opts.mode or "n" })
    end
  end
end

-- Load mappings and update only once
function M.load(vim_enter)
  if state.loaded then
    Logger.debug("already loaded", #state.queue)
    aucommands.register_queue()
    return
    -- else
  end
  state.load_start = vim.fn.reltime()
  -- require('what-key.plugins').setup()
  require("what-key.presets").setup()
  require("what-key.colors").setup()
  aucommands.setup()
  -- require("what-key.onkey").setup()
  Keys.setup()
  aucommands.register_queue(_, true)
  state.loaded = true
end

function M.reset()
  -- local mappings = Keys.mappings
  require("plenary.reload").reload_module("what-key")
  -- require("what-key.Keys").mappings = mappings
  require("what-key").setup()
end

return M
