-- Tests for lua/what-key/tree.lua

describe("what-key.tree", function()
  local Tree
  local util

  before_each(function()
    -- Reload the modules for each test
    package.loaded["what-key.tree"] = nil
    package.loaded["what-key.util"] = nil
    Tree = require("what-key.tree")
    util = require("what-key.util")
  end)

  -- Helper function to create properly formatted mappings
  local function create_mapping(keystr, label, cmd)
    local parsed = util.parse_keys(keystr)
    return {
      keys = parsed, -- parse_keys already returns {raw, internal, notation}
      label = label,
      cmd = cmd,
    }
  end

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
      local mapping = create_mapping("a", "Test", nil)
      tree:add(mapping)

      -- Get node using internal representation
      local parsed = util.parse_keys("a")
      local node = tree.root.children[parsed.internal[1]]

      assert.is_table(node)
      assert.is_not_nil(node.mapping)
      assert.equal("Test", node.mapping.label)
    end)

    it("should create intermediate nodes for multi-key sequences", function()
      local tree = Tree:new()
      local mapping = create_mapping("abc", "Test", nil)
      tree:add(mapping)

      -- Parse to get internal representation
      local parsed = util.parse_keys("abc")

      -- Should be able to navigate through intermediate nodes
      local node_a = tree.root.children[parsed.internal[1]]
      assert.is_table(node_a)

      local node_ab = node_a.children[parsed.internal[2]]
      assert.is_table(node_ab)

      local node_abc = node_ab.children[parsed.internal[3]]
      assert.is_table(node_abc)
      assert.equal("Test", node_abc.mapping.label)
    end)

    it("should store mapping data on leaf nodes", function()
      local tree = Tree:new()
      local mapping = create_mapping("x", "Test Label", "<cmd>echo 'test'<cr>")
      tree:add(mapping)

      local parsed = util.parse_keys("x")
      local node = tree.root.children[parsed.internal[1]]

      assert.is_table(node.mapping)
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
      local parsed = util.parse_keys("nonexistent")
      local node = tree:get(table.concat(parsed.internal))
      assert.is_nil(node)
    end)

    it("should support offset parameter to go up levels", function()
      local tree = Tree:new()
      local mapping = create_mapping("abc", "Test", nil)
      tree:add(mapping)

      local parsed = util.parse_keys("abc")
      local path_abc = table.concat(parsed.internal)
      local path_ab = table.concat(parsed.internal, "", 1, 2)

      -- Get node "abc" with offset -1 should give "ab"
      local node = tree:get(path_abc, -1)
      assert.is_table(node)
      assert.equal(path_ab, node.prefix_i)
    end)
  end)

  describe("Tree:path()", function()
    it("should return path from root to node", function()
      local tree = Tree:new()
      local mapping = create_mapping("abc", "Test", nil)
      tree:add(mapping)

      local parsed = util.parse_keys("abc")
      local path_abc = table.concat(parsed.internal)
      local path = tree:path(path_abc)

      assert.is_table(path)
      -- Path excludes root: a, ab, abc (one node per key, indexed by key position)
      assert.equal(3, #path)
      assert.equal(path_abc, path[3].prefix_i)
    end)

    it("should return empty table for non-existent path", function()
      local tree = Tree:new()
      local parsed = util.parse_keys("nonexistent")
      local path = tree:path(table.concat(parsed.internal))
      assert.is_table(path)
      assert.equal(0, #path)
    end)
  end)

  describe("Tree:walk()", function()
    it("should iterate over all nodes", function()
      local tree = Tree:new()
      local mapping_a = create_mapping("a", "A", nil)
      local mapping_b = create_mapping("b", "B", nil)
      tree:add(mapping_a)
      tree:add(mapping_b)

      local count = 0
      tree:walk(function(node)
        count = count + 1
      end)

      -- Should have at least 3 nodes: root, a, b
      assert.is_true(count >= 3)
    end)

    it("should call callback with node parameter", function()
      local tree = Tree:new()
      local mapping = create_mapping("x", "X", nil)
      tree:add(mapping)

      local parsed = util.parse_keys("x")
      local expected_prefix = table.concat(parsed.internal)

      local found_x = false
      tree:walk(function(node)
        if node.prefix_i == expected_prefix then
          found_x = true
        end
      end)

      assert.is_true(found_x)
    end)
  end)

  describe("Integration tests", function()
    it("should handle complex tree with multiple branches", function()
      local tree = Tree:new()
      tree:add(create_mapping("fa", "File A", nil))
      tree:add(create_mapping("fb", "File B", nil))
      tree:add(create_mapping("wa", "Window A", nil))
      tree:add(create_mapping("wb", "Window B", nil))

      -- Parse all the keys
      local fa_parsed = util.parse_keys("fa")
      local fb_parsed = util.parse_keys("fb")
      local wa_parsed = util.parse_keys("wa")
      local wb_parsed = util.parse_keys("wb")
      local f_parsed = util.parse_keys("f")
      local w_parsed = util.parse_keys("w")

      -- Should be able to retrieve all nodes
      assert.is_table(tree:get(table.concat(fa_parsed.internal)))
      assert.is_table(tree:get(table.concat(fb_parsed.internal)))
      assert.is_table(tree:get(table.concat(wa_parsed.internal)))
      assert.is_table(tree:get(table.concat(wb_parsed.internal)))

      -- Intermediate nodes should exist
      assert.is_table(tree:get(table.concat(f_parsed.internal)))
      assert.is_table(tree:get(table.concat(w_parsed.internal)))
    end)
  end)
end)
