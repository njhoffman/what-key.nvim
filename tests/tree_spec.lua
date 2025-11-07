-- Tests for lua/what-key/tree.lua

describe("what-key.tree", function()
  local Tree

  before_each(function()
    -- Reload the module for each test
    package.loaded["what-key.tree"] = nil
    Tree = require("what-key.tree")
  end)

  describe("Tree:new()", function()
    it("should create a new tree instance", function()
      local tree = Tree:new()
      assert.is_table(tree)
      assert.is_table(tree.root)
    end)

    it("should have root node with prefix_i empty string", function()
      local tree = Tree:new()
      assert.equal("", tree.root.prefix_i)
    end)
  end)

  describe("Tree:add()", function()
    it("should add a mapping to the tree", function()
      local tree = Tree:new()
      local mapping = {
        keys = { raw = "a" },
        label = "Test",
      }
      tree:add(mapping)
      local node = tree:get("a")
      assert.is_table(node)
      assert.equal("a", node.prefix_i)
    end)

    it("should create intermediate nodes for multi-key sequences", function()
      local tree = Tree:new()
      local mapping = {
        keys = { raw = "abc" },
        label = "Test",
      }
      tree:add(mapping)

      -- Should be able to get intermediate nodes
      local node_a = tree:get("a")
      local node_ab = tree:get("ab")
      local node_abc = tree:get("abc")

      assert.is_table(node_a)
      assert.is_table(node_ab)
      assert.is_table(node_abc)
    end)

    it("should store mapping data on leaf nodes", function()
      local tree = Tree:new()
      local mapping = {
        keys = { raw = "x" },
        label = "Test Label",
        cmd = "<cmd>echo 'test'<cr>",
      }
      tree:add(mapping)
      local node = tree:get("x")
      assert.equal("Test Label", node.mapping.label)
      assert.equal("<cmd>echo 'test'<cr>", node.mapping.cmd)
    end)
  end)

  describe("Tree:get()", function()
    it("should return root node for empty prefix", function()
      local tree = Tree:new()
      local node = tree:get("")
      assert.equal(tree.root, node)
    end)

    it("should return nil for non-existent prefix", function()
      local tree = Tree:new()
      local node = tree:get("nonexistent")
      assert.is_nil(node)
    end)

    it("should support offset parameter to go up levels", function()
      local tree = Tree:new()
      tree:add({ keys = { raw = "abc" }, label = "Test" })

      -- Get node "abc" with offset -1 should give "ab"
      local node = tree:get("abc", -1)
      assert.is_table(node)
      assert.equal("ab", node.prefix_i)
    end)
  end)

  describe("Tree:path()", function()
    it("should return path from root to node", function()
      local tree = Tree:new()
      tree:add({ keys = { raw = "abc" }, label = "Test" })

      local path = tree:path("abc")
      assert.is_table(path)
      -- Path should include root, a, ab, abc (4 nodes)
      assert.equal(4, #path)
    end)

    it("should return empty table for non-existent path", function()
      local tree = Tree:new()
      local path = tree:path("nonexistent")
      assert.is_table(path)
      assert.equal(0, #path)
    end)
  end)

  describe("Tree:walk()", function()
    it("should iterate over all nodes", function()
      local tree = Tree:new()
      tree:add({ keys = { raw = "a" }, label = "A" })
      tree:add({ keys = { raw = "b" }, label = "B" })

      local count = 0
      tree:walk(function(node)
        count = count + 1
      end)

      -- Should have at least 3 nodes: root, a, b
      assert.is_true(count >= 3)
    end)

    it("should call callback with node parameter", function()
      local tree = Tree:new()
      tree:add({ keys = { raw = "x" }, label = "X" })

      local found_x = false
      tree:walk(function(node)
        if node.prefix_i == "x" then
          found_x = true
        end
      end)

      assert.is_true(found_x)
    end)
  end)

  describe("Integration tests", function()
    it("should handle complex tree with multiple branches", function()
      local tree = Tree:new()
      tree:add({ keys = { raw = "fa" }, label = "File A" })
      tree:add({ keys = { raw = "fb" }, label = "File B" })
      tree:add({ keys = { raw = "wa" }, label = "Window A" })
      tree:add({ keys = { raw = "wb" }, label = "Window B" })

      -- Should be able to retrieve all nodes
      assert.is_table(tree:get("fa"))
      assert.is_table(tree:get("fb"))
      assert.is_table(tree:get("wa"))
      assert.is_table(tree:get("wb"))

      -- Intermediate nodes should exist
      assert.is_table(tree:get("f"))
      assert.is_table(tree:get("w"))
    end)
  end)
end)
