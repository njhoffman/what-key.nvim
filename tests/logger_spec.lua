-- Tests for lua/what-key/logger: the user's `logger` module is optional

describe("what-key.logger", function()
  local notify = vim.notify
  local shown

  before_each(function()
    package.loaded["what-key.logger"] = nil
    package.loaded["logger"] = nil
    package.preload["logger"] = nil
    shown = {}
    vim.notify = function(msg, level)
      table.insert(shown, { msg, level })
    end
  end)

  after_each(function()
    vim.notify = notify
    package.preload["logger"] = nil
    package.loaded["logger"] = nil
    package.loaded["what-key.logger"] = nil
  end)

  it("loads without it and still shows warnings and errors", function()
    local logger = require("what-key.logger")
    logger.debug("quiet")
    logger.warn("careful")
    logger.error("broken")
    assert.are.same({
      { "careful", vim.log.levels.WARN },
      { "broken", vim.log.levels.ERROR },
    }, shown)
  end)

  it("uses it when there is one", function()
    local messages = {}
    package.preload["logger"] = function()
      return {
        init = function(name)
          return {
            debug = function(_, msg)
              table.insert(messages, name .. ": " .. msg)
            end,
          }
        end,
      }
    end
    require("what-key.logger").debug("hello")
    assert.are.same({ "whatkey: hello" }, messages)
  end)
end)
