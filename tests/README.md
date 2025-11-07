# What-Key Tests

This directory contains tests for the what-key.nvim plugin using [Plenary.nvim](https://github.com/nvim-lua/plenary.nvim).

## Prerequisites

Install Plenary.nvim using your package manager:

```lua
-- Using lazy.nvim
{
  "nvim-lua/plenary.nvim",
}

-- Using packer
use "nvim-lua/plenary.nvim"
```

## Running Tests

### Run all tests

```bash
nvim --headless -u tests/init.lua \
  -c "PlenaryBustedDirectory tests/ {minimal_init = 'tests/init.lua', sequential = true}"
```

### Run a specific test file

```bash
nvim --headless -u tests/init.lua \
  -c "PlenaryBustedFile tests/tree_spec.lua"
```

### Run tests in sequential mode (recommended)

```bash
nvim --headless -u tests/init.lua \
  -c "PlenaryBustedDirectory tests/ {minimal_init = 'tests/init.lua', sequential = true}"
```

## Test Structure

- `tests/init.lua` - Minimal init file for test environment
- `tests/*_spec.lua` - Test files following Plenary's busted-style syntax
- `tests/integration/` - Integration tests (if present)

## Writing Tests

Tests use Plenary's busted-style syntax:

```lua
describe("Module name", function()
  before_each(function()
    -- Setup before each test
  end)

  after_each(function()
    -- Cleanup after each test
  end)

  it("should do something", function()
    assert.equal(expected, actual)
  end)
end)
```

## Available Assertions

- `assert.equal(expected, actual)`
- `assert.is_true(value)`
- `assert.is_false(value)`
- `assert.is_nil(value)`
- `assert.is_not_nil(value)`
- `assert.is_table(value)`
- `assert.is_string(value)`
- `assert.is_number(value)`
- `assert.has_no.errors(func)`
- `assert.truthy(value)`
- `assert.falsy(value)`

## CI Integration

Tests run automatically on push and pull requests via GitHub Actions. See `.github/workflows/ci.yml` for details.
