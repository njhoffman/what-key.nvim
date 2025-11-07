local state = {
  win = nil,
  buf = nil,
  rows = {},
  layout = nil, -- Store current layout for header updates
  content_height = 0, -- Store content height for scrollbar updates
  debug = {
    enabled = false,
    win = nil,
    buf = nil,
  },
  cursor = {
    row = 1,
    callback = nil,
    history = {},
  },
}

return state
