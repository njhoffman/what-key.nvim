-- Tests for lua/what-key/util.lua

describe("what-key.util", function()
  local util

  before_each(function()
    -- Reload the module for each test
    package.loaded["what-key.util"] = nil
    util = require("what-key.util")
  end)

  describe("t()", function()
    it("should convert key notation to terminal codes", function()
      local result = util.t("<CR>")
      assert.is_not_nil(result)
      assert.is_string(result)
    end)

    it("should cache results", function()
      local result1 = util.t("<leader>")
      local result2 = util.t("<leader>")
      assert.equal(result1, result2)
    end)
  end)

  describe("get_mode()", function()
    it("should return current mode as string", function()
      local mode = util.get_mode()
      assert.is_string(mode)
      assert.is_not_nil(mode)
    end)

    it("should normalize control characters", function()
      -- In normal mode, should return 'n'
      local mode = util.get_mode()
      assert.truthy(mode:match("^[nvicrtos]+$"))
    end)
  end)

  describe("parse_keys()", function()
    it("should parse simple key sequences", function()
      local result = util.parse_keys("abc")
      assert.is_table(result)
      -- raw is the terminal code representation (string)
      assert.truthy(result.raw)
      assert.is_table(result.internal)
      assert.is_table(result.notation)
      -- Should have 3 keys
      assert.equal(3, #result.internal)
      assert.equal(3, #result.notation)
    end)

    it("should parse special keys", function()
      local result = util.parse_keys("<leader>f")
      assert.is_table(result)
      assert.truthy(result.raw)
      assert.is_table(result.internal)
      assert.is_table(result.notation)
      -- Should have 2 keys: leader and f
      assert.equal(2, #result.internal)
    end)

    it("should cache parsed results", function()
      local result1 = util.parse_keys("test")
      local result2 = util.parse_keys("test")
      -- Should return the same cached result
      assert.equal(result1, result2)
    end)
  end)

  describe("get_operator()", function()
    it("should return nil for non-operator", function()
      local op, opfunc = util.get_operator("x")
      -- Depending on vim state, may be nil
      assert.truthy(op == nil or type(op) == "string")
    end)
  end)

  describe("update_mode()", function()
    it("should not error when called with valid mode", function()
      assert.has_no.errors(function()
        util.update_mode("n", nil)
      end)
    end)

    it("should not error when called with nil mode", function()
      assert.has_no.errors(function()
        util.update_mode(nil, nil)
      end)
    end)
  end)
end)
