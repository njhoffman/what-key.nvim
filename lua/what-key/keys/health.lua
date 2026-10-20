local state = require("what-key.keys.state")

local M = {}

function M.check_health()
  local Mapper = require("what-key.mapper")
  vim.health.start("WhatKey: checking conflicting keymaps")
  for _, tree in pairs(state.mappings) do
    Mapper.update_keymaps(tree.mode, tree.buf)
    tree.tree:walk( ---@param node Node
      function(node)
        local count = 0
        for _ in pairs(node.children) do
          count = count + 1
        end

        local auto_prefix = not node.mapping or (node.mapping.group == true and not node.mapping.cmd)
        if node.prefix_i ~= "" and count > 0 and not auto_prefix then
          local msg = ("conflicting keymap exists for mode **%q**, lhs: **%q**"):format(tree.mode, node.mapping.prefix)
          vim.health.warn(msg)
          local cmd = node.mapping.cmd or " "
          vim.health.info(("rhs: `%s`"):format(cmd))
        end
      end
    )
  end
  for _, dup in pairs(state.duplicates) do
    local msg = ""
    if dup.buf == dup.other.buffer then
      msg = "duplicate keymap"
    else
      msg = "buffer-local keymap overriding global"
    end
    msg = (msg .. " for mode **%q**, buf: %d, lhs: **%q**"):format(dup.mode, dup.buf or 0, dup.prefix)
    if dup.buf == dup.other.buffer then
      vim.health.error(msg)
    else
      vim.health.warn(msg)
    end
    vim.health.info(("old rhs: `%s`"):format(dup.other.rhs or ""))
    vim.health.info(("new rhs: `%s`"):format(dup.cmd or ""))
  end
end

return M
