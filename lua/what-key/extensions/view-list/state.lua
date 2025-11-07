local state = {
  win = nil,
  buf = nil,
  rows = {},
  layout = nil, -- Store current layout for header updates
  content_height = 0, -- Store content height for scrollbar updates
  initial_column_width = nil, -- Preserved column width when resize_dynamic = false
  initial_max_label_width = nil, -- Preserved label width for right alignment consistency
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
