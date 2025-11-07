-- Performance tests for what-key.nvim

describe("what-key performance", function()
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

  describe("Parse key caching", function()
    it("should cache parse_keys results", function()
      local key = "<leader>ff"

      -- First call
      local start1 = vim.loop.hrtime()
      local result1 = util.parse_keys(key)
      local time1 = (vim.loop.hrtime() - start1) / 1000000 -- Convert to ms

      -- Second call (should be cached)
      local start2 = vim.loop.hrtime()
      local result2 = util.parse_keys(key)
      local time2 = (vim.loop.hrtime() - start2) / 1000000

      -- Verify same result
      assert.equal(result1, result2)

      -- Cache should be significantly faster (at least 2x)
      -- Note: This may be flaky in CI, but good for local testing
      if time1 > 0.001 then -- Only check if measurable
        assert.is_true(time2 < time1 / 2, string.format("Cache not faster: %.3fms vs %.3fms", time1, time2))
      end
    end)

    it("should handle cache with many keys efficiently", function()
      local keys = {}
      for i = 1, 1000 do
        keys[i] = string.format("<leader>%d", i)
      end

      -- Parse all keys
      local start = vim.loop.hrtime()
      for _, key in ipairs(keys) do
        util.parse_keys(key)
      end
      local time_first = (vim.loop.hrtime() - start) / 1000000

      -- Parse again (all cached)
      start = vim.loop.hrtime()
      for _, key in ipairs(keys) do
        util.parse_keys(key)
      end
      local time_cached = (vim.loop.hrtime() - start) / 1000000

      -- Cached should be much faster
      assert.is_true(time_cached < time_first / 3, string.format("Cache not efficient: %.3fms vs %.3fms", time_first, time_cached))
    end)
  end)

  describe("Tree operations performance", function()
    it("should handle adding many mappings efficiently", function()
      local tree = Tree:new()
      local count = 1000

      local start = vim.loop.hrtime()
      for i = 1, count do
        local parsed = util.parse_keys(string.format("a%d", i))
        tree:add({
          keys = parsed,
          label = "Test " .. i,
          cmd = "<cmd>echo '" .. i .. "'<cr>",
        })
      end
      local time = (vim.loop.hrtime() - start) / 1000000

      -- Should take less than 100ms for 1000 items
      assert.is_true(time < 100, string.format("Tree add too slow: %.3fms for %d items", time, count))
    end)

    it("should retrieve nodes efficiently", function()
      local tree = Tree:new()

      -- Add mappings
      for i = 1, 100 do
        local parsed = util.parse_keys(string.format("t%d", i))
        tree:add({
          keys = parsed,
          label = "Test " .. i,
        })
      end

      -- Measure retrieval
      local start = vim.loop.hrtime()
      for i = 1, 100 do
        local parsed = util.parse_keys(string.format("t%d", i))
        tree:get(table.concat(parsed.internal))
      end
      local time = (vim.loop.hrtime() - start) / 1000000

      -- Should be very fast (< 10ms for 100 lookups)
      assert.is_true(time < 10, string.format("Tree get too slow: %.3fms for 100 lookups", time))
    end)

    it("should walk tree efficiently", function()
      local tree = Tree:new()

      -- Add many mappings
      for i = 1, 500 do
        local parsed = util.parse_keys(string.format("x%d", i))
        tree:add({
          keys = parsed,
          label = "Test " .. i,
        })
      end

      -- Measure walk
      local count = 0
      local start = vim.loop.hrtime()
      tree:walk(function()
        count = count + 1
      end)
      local time = (vim.loop.hrtime() - start) / 1000000

      -- Should walk fast (< 20ms for 500+ nodes)
      assert.is_true(time < 20, string.format("Tree walk too slow: %.3fms for %d nodes", time, count))
      assert.is_true(count >= 500) -- At least all leaf nodes
    end)
  end)

  describe("Registration performance", function()
    it("should register many keymaps efficiently", function()
      what_key.setup({})

      local mappings = {}
      for i = 1, 100 do
        mappings[string.format("%d", i)] = { "<cmd>echo '" .. i .. "'<cr>", "Command " .. i }
      end

      local start = vim.loop.hrtime()
      what_key.register(mappings, { prefix = "<leader>" })
      local time = (vim.loop.hrtime() - start) / 1000000

      -- Should register quickly (< 50ms for 100 mappings)
      assert.is_true(time < 50, string.format("Register too slow: %.3fms for 100 mappings", time))
    end)

    it("should handle repeated setup efficiently", function()
      local times = {}

      for i = 1, 3 do
        package.loaded["what-key"] = nil
        what_key = require("what-key")

        local start = vim.loop.hrtime()
        what_key.setup({})
        what_key.load()
        times[i] = (vim.loop.hrtime() - start) / 1000000
      end

      -- Setup should be consistent (no significant degradation)
      local avg = (times[1] + times[2] + times[3]) / 3
      for i, time in ipairs(times) do
        assert.is_true(
          time < avg * 1.5,
          string.format("Setup #%d too slow: %.3fms vs avg %.3fms", i, time, avg)
        )
      end
    end)
  end)

  describe("Memory efficiency", function()
    it("should not leak memory with repeated operations", function()
      what_key.setup({})

      -- Get baseline memory
      collectgarbage("collect")
      local mem_before = collectgarbage("count")

      -- Perform many operations
      for i = 1, 1000 do
        what_key.register({
          x = { "<cmd>echo 'test'<cr>", "Test" },
        }, { prefix = "<leader>" .. i })
      end

      -- Force garbage collection
      collectgarbage("collect")
      local mem_after = collectgarbage("count")

      -- Memory increase should be reasonable (< 5MB for 1000 registrations)
      local mem_increase = mem_after - mem_before
      assert.is_true(
        mem_increase < 5000,
        string.format("Memory increase too large: %.2f KB", mem_increase)
      )
    end)
  end)

  describe("Benchmarks", function()
    it("should print performance metrics", function()
      local metrics = {}

      -- Parse keys benchmark
      local start = vim.loop.hrtime()
      for i = 1, 10000 do
        util.parse_keys("<leader>f")
      end
      metrics.parse_keys_10k = (vim.loop.hrtime() - start) / 1000000

      -- Tree add benchmark
      local tree = Tree:new()
      start = vim.loop.hrtime()
      for i = 1, 1000 do
        local parsed = util.parse_keys(string.format("m%d", i))
        tree:add({ keys = parsed, label = "Test" })
      end
      metrics.tree_add_1k = (vim.loop.hrtime() - start) / 1000000

      -- Tree get benchmark
      start = vim.loop.hrtime()
      for i = 1, 1000 do
        local parsed = util.parse_keys(string.format("m%d", i))
        tree:get(table.concat(parsed.internal))
      end
      metrics.tree_get_1k = (vim.loop.hrtime() - start) / 1000000

      -- Print results
      print("\n=== Performance Metrics ===")
      print(string.format("parse_keys (10k):  %.2f ms", metrics.parse_keys_10k))
      print(string.format("tree:add (1k):     %.2f ms", metrics.tree_add_1k))
      print(string.format("tree:get (1k):     %.2f ms", metrics.tree_get_1k))
      print("==========================\n")

      -- This test always passes, it's just for info
      assert.is_true(true)
    end)
  end)
end)
