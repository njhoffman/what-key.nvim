-- Edge case and boundary tests for what-key.nvim

describe("what-key edge cases", function()
  local what_key, util, Tree

  before_each(function()
    -- Clean state
    for module, _ in pairs(package.loaded) do
      if module:match("^what%-key") then
        package.loaded[module] = nil
      end
    end
    what_key = require("what-key")
    util = require("what-key.util")
    Tree = require("what-key.tree")
  end)

  describe("Empty and nil inputs", function()
    it("should handle empty keymap registration", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({}, {})
      end)
    end)

    it("should handle nil prefix", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'test'<cr>", "Test" },
        }, { prefix = nil })
      end)
    end)

    it("should handle empty prefix string", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'test'<cr>", "Test" },
        }, { prefix = "" })
      end)
    end)

    it("should handle empty label", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'test'<cr>", "" },
        }, { prefix = "<leader>" })
      end)
    end)

    it("should handle nil label", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'test'<cr>", nil },
        }, { prefix = "<leader>" })
      end)
    end)
  end)

  describe("Special characters and key combinations", function()
    it("should handle control characters", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["<C-a>"] = { "<cmd>echo 'ctrl-a'<cr>", "Control A" },
          ["<C-b>"] = { "<cmd>echo 'ctrl-b'<cr>", "Control B" },
        }, {})
      end)
    end)

    it("should handle alt/meta keys", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["<M-a>"] = { "<cmd>echo 'alt-a'<cr>", "Alt A" },
          ["<A-b>"] = { "<cmd>echo 'alt-b'<cr>", "Alt B" },
        }, {})
      end)
    end)

    it("should handle function keys", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["<F1>"] = { "<cmd>help<cr>", "Help" },
          ["<F12>"] = { "<cmd>echo 'F12'<cr>", "F12" },
        }, {})
      end)
    end)

    it("should handle special character keys", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["<Tab>"] = { "<cmd>echo 'tab'<cr>", "Tab" },
          ["<CR>"] = { "<cmd>echo 'enter'<cr>", "Enter" },
          ["<Esc>"] = { "<cmd>echo 'escape'<cr>", "Escape" },
          ["<Space>"] = { "<cmd>echo 'space'<cr>", "Space" },
        }, {})
      end)
    end)

    it("should handle backslash and pipe", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["\\"] = { "<cmd>echo 'backslash'<cr>", "Backslash" },
          ["|"] = { "<cmd>echo 'pipe'<cr>", "Pipe" },
        }, {})
      end)
    end)
  end)

  describe("Deep nesting", function()
    it("should handle deeply nested groups", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = {
            name = "Level 1",
            b = {
              name = "Level 2",
              c = {
                name = "Level 3",
                d = {
                  name = "Level 4",
                  e = { "<cmd>echo 'deep'<cr>", "Deep Command" },
                },
              },
            },
          },
        }, { prefix = "<leader>" })
      end)
    end)

    it("should handle many keys at same level", function()
      what_key.setup({})
      local mappings = {}
      for i = 1, 26 do
        local letter = string.char(96 + i) -- a-z
        mappings[letter] = { "<cmd>echo '" .. letter .. "'<cr>", "Letter " .. letter:upper() }
      end

      assert.has_no.errors(function()
        what_key.register(mappings, { prefix = "<leader>" })
      end)
    end)
  end)

  describe("Mode-specific edge cases", function()
    it("should handle multiple modes for same key", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          j = { "<cmd>echo 'normal j'<cr>", "Normal J" },
        }, { mode = "n", prefix = "<leader>" })

        what_key.register({
          j = { "<cmd>echo 'visual j'<cr>", "Visual J" },
        }, { mode = "v", prefix = "<leader>" })
      end)
    end)

    it("should handle operator-pending mode", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          i = {
            name = "inner",
            w = { "iw", "inner word" },
          },
        }, { mode = "o" })
      end)
    end)

    it("should handle terminal mode", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          ["<Esc>"] = { [[<C-\><C-n>]], "Exit Terminal" },
        }, { mode = "t" })
      end)
    end)
  end)

  describe("Buffer-specific edge cases", function()
    it("should handle invalid buffer number", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'test'<cr>", "Test" },
        }, { buffer = 99999, prefix = "<leader>" })
      end)
    end)

    it("should handle multiple buffers with same keys", function()
      what_key.setup({})
      local buf1 = vim.api.nvim_create_buf(false, true)
      local buf2 = vim.api.nvim_create_buf(false, true)

      assert.has_no.errors(function()
        what_key.register({
          t = { "<cmd>echo 'buf1'<cr>", "Buffer 1" },
        }, { buffer = buf1, prefix = "<leader>" })

        what_key.register({
          t = { "<cmd>echo 'buf2'<cr>", "Buffer 2" },
        }, { buffer = buf2, prefix = "<leader>" })
      end)

      -- Cleanup
      vim.api.nvim_buf_delete(buf1, { force = true })
      vim.api.nvim_buf_delete(buf2, { force = true })
    end)
  end)

  describe("Utility function edge cases", function()
    it("should handle parse_keys with empty string", function()
      local result = util.parse_keys("")
      assert.is_table(result)
      assert.is_table(result.internal)
      assert.is_table(result.notation)
    end)

    it("should handle parse_keys with long sequences", function()
      local long_seq = string.rep("a", 100)
      assert.has_no.errors(function()
        util.parse_keys(long_seq)
      end)
    end)

    it("should handle parse_keys with unicode characters", function()
      assert.has_no.errors(function()
        util.parse_keys("α")
        util.parse_keys("中")
        util.parse_keys("🔥")
      end)
    end)

    it("should handle t() with special sequences", function()
      assert.has_no.errors(function()
        util.t("<leader>")
        util.t("<CR>")
        util.t("<C-w>")
        util.t("<M-x>")
      end)
    end)
  end)

  describe("Tree structure edge cases", function()
    it("should handle empty tree operations", function()
      local tree = Tree:new()
      assert.is_table(tree:get(""))
      assert.is_table(tree:path(""))

      local count = 0
      tree:walk(function()
        count = count + 1
      end)
      assert.equal(1, count) -- just root
    end)

    it("should handle getting parent with offset beyond root", function()
      local tree = Tree:new()
      assert.has_no.errors(function()
        tree:get("", -10) -- Should not error
      end)
    end)
  end)

  describe("Configuration edge cases", function()
    it("should handle invalid window position", function()
      assert.has_no.errors(function()
        what_key.setup({
          window = {
            position = "invalid",
          },
        })
      end)
    end)

    it("should handle negative layout dimensions", function()
      assert.has_no.errors(function()
        what_key.setup({
          layout = {
            height = { min = -1, max = -10 },
            width = { min = -5, max = -1 },
          },
        })
      end)
    end)

    it("should handle very large layout dimensions", function()
      assert.has_no.errors(function()
        what_key.setup({
          layout = {
            height = { min = 1000, max = 10000 },
            width = { min = 1000, max = 10000 },
          },
        })
      end)
    end)

    it("should handle empty triggers list", function()
      assert.has_no.errors(function()
        what_key.setup({
          triggers = {},
          triggers_nowait = {},
        })
      end)
    end)
  end)

  describe("Concurrent operations", function()
    it("should handle rapid register calls", function()
      what_key.setup({})
      assert.has_no.errors(function()
        for i = 1, 100 do
          what_key.register({
            [tostring(i)] = { "<cmd>echo '" .. i .. "'<cr>", "Command " .. i },
          }, { prefix = "<leader>" })
        end
      end)
    end)

    it("should handle register and load called together", function()
      what_key.setup({})
      assert.has_no.errors(function()
        what_key.register({
          a = { "<cmd>echo 'a'<cr>", "A" },
        }, { prefix = "<leader>" })
        what_key.load()
        what_key.register({
          b = { "<cmd>echo 'b'<cr>", "B" },
        }, { prefix = "<leader>" })
      end)
    end)
  end)
end)
