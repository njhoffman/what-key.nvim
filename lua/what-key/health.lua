-- :checkhealth what-key
local M = {}

function M.check()
  require("what-key.keys.health").check_health()
end

return M
