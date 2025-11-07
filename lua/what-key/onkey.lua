local timeoutlen = vim.o.timeoutlen

local state = {}

-- operators show as g@
local last = { mode = nil, key = nil, typed = nil }
local on_key = function(key, typed)
  state.mode = vim.api.nvim_get_mode().mode
  local key_s = vim.fn.strtrans(key)
  if tostring(key_s) == "<t_ýg>" then
    key_s = ""
  end

  local typed_s = vim.fn.keytrans(typed)

  local is_diff = last.mode ~= state.mode or last.key ~= key_s or last.typed ~= typed_s
  local is_movement = state.mode == "n"
    and (
      (key_s == "g" and typed_s == "j")
      or (key_s == "g" and typed_s == "k")
      or (key_s == "h" and typed_s == "h")
      or (key_s == "l" and typed_s == "l")
    )
  if state.mode ~= "i" and is_diff and typed_s ~= "" and not is_movement then
    vim.dbglog("   ", string.format("%-2s", state.mode), string.format("%10s", key_s), string.format("%8s", typed_s))
  end
  last = { mode = state.mode, key = key_s, typed = typed_s }
end

local on_mode = function(ev)
  local from, to = unpack(vim.split(ev.match, ":"))
  local is_operator = to == "no" or to == "v"

  vim.dbglog(
    string.format("%2s", from),
    string.format(":%-2s", to),
    string.format("%19s", is_operator and vim.v.operator or " "),
    string.format("%-2s", is_operator and vim.v.operator == "g@" and vim.o.operatorfunc or "")
  )
end

local setup = function()
  -- Setup function is currently disabled
  -- Can be enabled for debug mode key tracking
end

return { setup = setup }
