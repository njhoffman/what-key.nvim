-- Integration tests for what-key.nvim

describe("what-key integration", function()
  local what_key

  before_each(function()
    -- Clean state before each test
    for module, _ in pairs(package.loaded) do
      if module:match("^what%-key") then
        package.loaded[module] = nil
      end
    end
    what_key = require("what-key")
  end)

  describe("setup()", function()
    it("should initialize without errors", function()
      assert.has_no.errors(function()
        what_key.setup({})
      end)
    end)

    it("should accept custom configuration", function()
      assert.has_no.errors(function()
        what_key.setup({
          plugins = {
            marks = true,
            registers = false,
          },
          window = {
            border = "single",
            position = "bottom",
          },
        })
      end)
    end)

    it("should work with minimal config", function()
      assert.has_no.errors(function()
        what_key.setup()
      end)
    end)
  end)

  describe("register()", function()
    it("should register keymaps without errors", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({
          f = {
            name = "file",
            f = { "<cmd>echo 'find file'<cr>", "Find File" },
            r = { "<cmd>echo 'recent'<cr>", "Recent" },
          },
        }, { prefix = "<leader>" })
      end)
    end)

    it("should handle nested groups", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({
          f = {
            name = "file",
            s = {
              name = "search",
              g = { "<cmd>echo 'search'<cr>", "Grep" },
            },
          },
        }, { prefix = "<leader>" })
      end)
    end)

    it("should register for different modes", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({
          j = { "<cmd>echo 'down'<cr>", "Down" },
          k = { "<cmd>echo 'up'<cr>", "Up" },
        }, { mode = "v", prefix = "" })
      end)
    end)

    it("should handle buffer-local mappings", function()
      what_key.setup({})
      local buf = vim.api.nvim_get_current_buf()

      assert.has_no.errors(function()
        what_key.register({
          t = { "<cmd>echo 'test'<cr>", "Test" },
        }, { buffer = buf, prefix = "<leader>" })
      end)
    end)
  end)

  describe("add() - v2 API", function()
    it("should add keymaps with v2 syntax", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.add({
          { "<leader>f", group = "file" },
          { "<leader>ff", "<cmd>echo 'find'<cr>", desc = "Find File" },
        })
      end)
    end)

    it("should queue every mapping translated to the v1 register format", function()
      local state = require("what-key.state")
      what_key.setup({})
      state.queue = {}

      local cb = function() end
      what_key.add({
        { "<leader>f", group = "file", icon = "F" },
        { "<leader>ff", "<cmd>echo 'find'<cr>", desc = "Find File", silent = true },
        {
          "<leader>fc",
          cb,
          desc = function()
            return "Callback"
          end,
          mode = "x",
        },
        { "<leader>fd", desc = "Desc only" },
      })

      assert.equal(4, #state.queue)
      assert.same({ { ["<leader>f"] = { name = "file", icon = "F" } }, { mode = "n" } }, state.queue[1])
      assert.same(
        { { ["<leader>ff"] = { "<cmd>echo 'find'<cr>", "Find File", silent = true } }, { mode = "n" } },
        state.queue[2]
      )
      assert.same({ { ["<leader>fc"] = { cb, "Callback" } }, { mode = "x" } }, state.queue[3])
      assert.same({ { ["<leader>fd"] = { "Desc only" } }, { mode = "n" } }, state.queue[4])
      state.queue = {}
    end)

    it("should queue one entry per mode for multi-mode mappings", function()
      local state = require("what-key.state")
      what_key.setup({})
      state.queue = {}

      what_key.add({ { "<leader>g", "<cmd>echo 'g'<cr>", desc = "G", mode = { "n", "v" } } })

      assert.equal(2, #state.queue)
      assert.equal("n", state.queue[1][2].mode)
      assert.equal("v", state.queue[2][2].mode)
      state.queue = {}
    end)

    it("should resolve icon tables and functions", function()
      local state = require("what-key.state")
      what_key.setup({})
      state.queue = {}

      what_key.add({
        { "<leader>i", group = "icons", icon = { icon = "I" } },
        {
          "<leader>j",
          group = "fn",
          icon = function()
            return "J"
          end,
        },
      })

      assert.equal("I", state.queue[1][1]["<leader>i"].icon)
      assert.equal("J", state.queue[2][1]["<leader>j"].icon)
      state.queue = {}
    end)

    it("should skip invalid entries without erroring", function()
      local state = require("what-key.state")
      what_key.setup({})
      state.queue = {}

      assert.has_no.errors(function()
        what_key.add({ { nil, desc = "no lhs" }, { "<leader>e" } })
      end)
      assert.equal(0, #state.queue)
    end)
  end)

  describe("register() with multiple modes", function()
    it("should not share the opts table between queued modes", function()
      local state = require("what-key.state")
      what_key.setup({})
      state.queue = {}

      local opts = { mode = { "n", "x" }, prefix = "<leader>" }
      what_key.register({ r = { "<cmd>echo 'r'<cr>", "R" } }, opts)

      assert.equal(2, #state.queue)
      assert.equal("n", state.queue[1][2].mode)
      assert.equal("x", state.queue[2][2].mode)
      assert.equal("<leader>", state.queue[2][2].prefix)
      assert.same({ "n", "x" }, opts.mode)
      state.queue = {}
    end)
  end)

  describe("health", function()
    it("should expose check() for :checkhealth what-key", function()
      what_key.setup({})
      assert.is_function(require("what-key.health").check)
      assert.has_no.errors(function()
        vim.cmd("checkhealth what-key")
      end)
    end)
  end)

  describe("Plugin integration", function()
    it("should work with marks plugin enabled", function()
      assert.has_no.errors(function()
        what_key.setup({
          plugins = {
            marks = true,
          },
        })
      end)
    end)

    it("should work with registers plugin enabled", function()
      assert.has_no.errors(function()
        what_key.setup({
          plugins = {
            registers = true,
          },
        })
      end)
    end)

    it("should work with spelling plugin enabled", function()
      assert.has_no.errors(function()
        what_key.setup({
          plugins = {
            spelling = {
              enabled = true,
              suggestions = 20,
            },
          },
        })
      end)
    end)

    it("should work with presets enabled", function()
      assert.has_no.errors(function()
        what_key.setup({
          plugins = {
            presets = {
              operators = true,
              motions = true,
              text_objects = true,
              windows = true,
              nav = true,
              z = true,
              g = true,
            },
          },
        })
      end)
    end)
  end)

  describe("Edge cases", function()
    it("should handle empty registration", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({}, {})
      end)
    end)

    it("should handle special characters in keys", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({
          ["<C-w>"] = {
            name = "window",
            h = { "<C-w>h", "Left" },
            j = { "<C-w>j", "Down" },
          },
        }, { prefix = "" })
      end)
    end)

    it("should handle function callbacks", function()
      what_key.setup({})

      assert.has_no.errors(function()
        what_key.register({
          t = {
            function()
              vim.notify("test")
            end,
            "Test Function",
          },
        }, { prefix = "<leader>" })
      end)
    end)
  end)

  describe("State management", function()
    it("should properly initialize state", function()
      what_key.setup({})
      local state = require("what-key.state")

      assert.is_table(state)
      assert.is_boolean(state.loaded)
    end)

    it("should track loaded status", function()
      local state = require("what-key.state")
      what_key.setup({})
      what_key.load()

      assert.is_true(state.loaded)
    end)
  end)
end)
