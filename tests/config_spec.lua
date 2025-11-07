-- Tests for lua/what-key/config.lua

describe("what-key.config", function()
  local Config

  before_each(function()
    -- Reload the module for each test
    package.loaded["what-key.config"] = nil
    Config = require("what-key.config")
  end)

  describe("Default configuration", function()
    it("should have default options table", function()
      assert.is_table(Config.options)
    end)

    it("should have plugins configuration", function()
      assert.is_table(Config.options.plugins)
      assert.is_not_nil(Config.options.plugins.marks)
      assert.is_not_nil(Config.options.plugins.registers)
      assert.is_not_nil(Config.options.plugins.spelling)
      -- presets is at top level, not under plugins
      assert.is_not_nil(Config.options.presets)
    end)

    it("should have window configuration", function()
      assert.is_table(Config.options.window)
      assert.is_not_nil(Config.options.window.border)
      assert.is_not_nil(Config.options.window.position)
      assert.is_table(Config.options.window.margin)
      assert.is_table(Config.options.window.padding)
    end)

    it("should have layout configuration", function()
      assert.is_table(Config.options.layout)
      assert.is_table(Config.options.layout.height)
      assert.is_table(Config.options.layout.width)
      assert.is_not_nil(Config.options.layout.spacing)
      assert.is_not_nil(Config.options.layout.align)
    end)

    it("should have icons configuration", function()
      assert.is_table(Config.options.icons)
      assert.is_not_nil(Config.options.icons.breadcrumb)
      assert.is_not_nil(Config.options.icons.separator)
      assert.is_not_nil(Config.options.icons.group)
    end)

    it("should have triggers configuration", function()
      assert.is_not_nil(Config.options.triggers)
      assert.is_table(Config.options.triggers_nowait)
      assert.is_table(Config.options.triggers_blacklist)
    end)
  end)

  describe("setup()", function()
    it("should accept custom configuration", function()
      local custom = {
        icons = {
          separator = "=>",
          group = ">>",
        },
      }
      Config.setup(custom)
      assert.equal("=>", Config.options.icons.separator)
      assert.equal(">>", Config.options.icons.group)
    end)

    it("should merge custom config with defaults", function()
      local custom = {
        icons = {
          separator = "->",
        },
      }
      Config.setup(custom)
      assert.equal("->", Config.options.icons.separator)
      -- Other icon options should still have default values
      assert.is_not_nil(Config.options.icons.breadcrumb)
      assert.is_not_nil(Config.options.icons.group)
    end)

    it("should not error with empty config", function()
      assert.has_no.errors(function()
        Config.setup({})
      end)
    end)

    it("should not error with nil config", function()
      assert.has_no.errors(function()
        Config.setup(nil)
      end)
    end)
  end)

  describe("Namespace", function()
    it("should have a namespace ID", function()
      assert.is_number(Config.namespace)
      assert.is_true(Config.namespace >= 0)
    end)
  end)

  describe("Configuration validation", function()
    it("should have valid window position", function()
      local pos = Config.options.window.position
      assert.truthy(pos == "bottom" or pos == "top")
    end)

    it("should have valid layout alignment", function()
      local align = Config.options.layout.align
      assert.truthy(align == "left" or align == "center" or align == "right")
    end)

    it("should have numeric layout bounds", function()
      assert.is_number(Config.options.layout.height.min)
      assert.is_number(Config.options.layout.height.max)
      assert.is_number(Config.options.layout.width.min)
      assert.is_number(Config.options.layout.width.max)
    end)

    it("should have valid margin and padding arrays", function()
      assert.is_table(Config.options.window.margin)
      assert.is_table(Config.options.window.padding)
      assert.equal(4, #Config.options.window.margin)
      assert.equal(4, #Config.options.window.padding)
    end)
  end)
end)
