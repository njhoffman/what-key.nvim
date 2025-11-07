local Config = require("what-key.config")

local M = {}

-- stylua: ignore
local links = {
  -- [""]         = "Function",
  Key            = "Function",
  KeyBuffer      = "Function", -- Buffer-local keys (defaults to same as Key)
  Separator      = "Comment",
  Operator       = "Keyword",
  Group          = "Keyword",
  Multi          = "Keyword",
  Desc           = "Identifier",
  Float          = "NormalFloat",
  Value          = "Comment",
  Border         = "FloatBorder",
  Mode           = 'Special',
  Scrollbar      = "PmenuSbar",
  ScrollbarThumb = "PmenuThumb",
}

function M.setup()
  for k, v in pairs(links) do
    vim.api.nvim_set_hl(0, "WhatKey" .. k, { link = v, default = true })
    if vim.tbl_contains(Config.options.mode_highlights, k:lower()) then
      for _, mode in pairs({ "Normal", "Insert", "Command", "Operator", "Visual" }) do
        vim.api.nvim_set_hl(0, "WhatKey" .. k .. mode, { link = v, default = true })
      end
    end
  end

  -- Set FloatTitle to have transparent background (inherits from Normal)
  vim.api.nvim_set_hl(0, "WhatKeyFloatTitle", { bg = "NONE", default = true })
end

return M
