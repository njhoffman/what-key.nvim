# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**what-key.nvim** is a Neovim plugin (0.5+) that displays a popup window showing possible key binding completions as you type. It uses a tree-based hierarchical mapping system with automatic keymap discovery, mode-aware organization, and buffer-local support.

## Development Commands

### Formatting and Linting
```bash
# Format all Lua files (required before committing)
stylua lua/ plugin/

# Lint the codebase
selene lua/
```

### Testing
```bash
# Run tests (requires Plenary.nvim installed)
nvim --headless -u tests/init.lua -c "PlenaryBustedDirectory tests/ {minimal_init = 'tests/init.lua', sequential = true}"

# Check plugin health
nvim -c "checkhealth what-key"
```

### Development Workflow
```lua
-- Reload the plugin during development (in running Neovim)
:lua package.loaded['what-key'] = nil
:lua require('what-key').setup()
```

## Architecture Overview

### Core Design Pattern

The plugin uses a **prefix tree (trie) structure** where each keymap forms a hierarchical path. Key architectural components:

- **Tree-based storage**: Each mode+buffer combination gets its own tree for O(1) lookup
- **Hook system**: Automatic keymaps that trigger the popup using a secret character (Þ) for `<nop>` mappings
- **Mode-aware**: Separate trees for normal, visual, insert, operator-pending, etc.
- **Buffer-scoped**: Supports both global and buffer-local mappings merged on-demand

### Module Organization

```
lua/what-key/
├── init.lua          # Public API: setup(), register(), add(), load()
├── config.lua        # Configuration defaults and validation
├── start.lua         # Startup: start(), start_command(), event loop
├── state.lua         # Global plugin state management
├── tree.lua          # Tree data structure: add(), get(), path(), walk()
│
├── keys/             # Keymap registration and hook management
│   ├── init.lua      # Main interface: register(), update(), setup()
│   ├── state.lua     # Trees by mode+buffer, operators, blacklist
│   ├── hooks.lua     # Hook system: hook_add(), hook_del(), add_hooks()
│   └── health.lua    # :checkhealth integration
│
├── mapper/           # Keymap parsing and formatting
│   ├── init.lua      # get_tree(), update_keymaps(), get_mappings(), format_keys()
│   └── parser.lua    # Parse user-defined mapping tables
│
├── view/             # Main event loop and execution
│   ├── init.lua      # on_keys(), read_pending(), execute(), handle_mapping()
│   └── state.lua     # Current keys, mode, register, count, timing
│
├── extensions/       # UI rendering system
│   └── view-list/    # List-based UI (primary extension)
│       ├── init.lua      # Main renderer: render()
│       ├── window.lua    # Popup window management
│       ├── layout/       # Layout components (list, breadcrumbs)
│       └── actions.lua   # User actions (scroll, navigate, exit)
│
├── plugins/          # Built-in plugin system
│   ├── marks.lua         # Show marks on ' and `
│   ├── registers.lua     # Show registers on " and <C-r>
│   ├── spelling.lua      # Spelling suggestions on z=
│   └── presets/          # Default keybinding help
│
└── logger/           # Logging system
    └── init.lua      # trace(), debug(), info(), warn(), error()
```

### Key Execution Flow

1. **Plugin Load**: `init.lua:setup()` schedules load on VimEnter
2. **Initialization**: `load()` sets up presets, colors, autocommands, and key system
3. **Key Registration**: `keys/init.lua:update()` syncs vim keymaps → `mapper` → tree storage
4. **Hook Creation**: `keys/hooks.lua:add_hooks()` creates trigger keymaps for group leaders
5. **User Input**: Pressing a hooked key calls `start.lua:start()`
6. **Event Loop**: `view/init.lua:on_keys()` handles:
   - Reading pending input (`read_pending()`)
   - Getting available mappings (`mapper.get_mappings()`)
   - Rendering UI (`extensions.view-list.render()`)
   - Waiting for next key (`getchar()`)
7. **Execution**: On completion, `execute()` feeds keys or calls mapping function

### Critical Implementation Details

**Tree Storage Pattern**:
```lua
-- Each mode+buffer gets a unique tree
state.mappings["n"]    = { mode = "n", buf = nil, tree = Tree:new() }
state.mappings["n123"] = { mode = "n", buf = 123, tree = Tree:new() }
```

**Hook System**: Uses `Þ` (special character) in `<nop>` mappings to respect `timeoutlen` while triggering the popup automatically.

**Operator Integration**: Operators (d, y, c) are tracked separately and trigger motion/text-object completion mode.

**Mapping Merge**: Both global and buffer-local trees are queried and merged when building the UI.

## Common Development Tasks

### Adding a New Built-in Plugin

1. Create `lua/what-key/plugins/my-plugin.lua`
2. Export: `name`, `actions`, `setup()`, `run()`
3. Enable in config: `plugins = { ['my-plugin'] = true }`

### Adding a New Preset

1. Add to `lua/what-key/presets/defaults.lua`
2. Export from `lua/what-key/presets/init.lua`
3. Users enable with: `presets = { my_preset = true }`

### Modifying the UI

- **Window**: `lua/what-key/extensions/view-list/window.lua`
- **Layout**: `lua/what-key/extensions/view-list/layout/init.lua`
- **List rendering**: `lua/what-key/extensions/view-list/layout/list.lua`
- **Key formatting**: `lua/what-key/mapper/init.lua:format_keys()`

### Adding Highlight Groups

Edit `lua/what-key/colors.lua` to define new highlight links.

## Important Notes

- **Never create manual triggers**: The plugin automatically hooks keymaps. Manual `:WhichKey` triggers in user config are a sign of misconfiguration.
- **Respect the tree structure**: All mapping operations should go through the tree API, not direct manipulation.
- **Mode awareness**: Always consider which mode(s) a change affects (normal, visual, operator-pending, etc.).
- **Buffer locality**: Be aware of global vs buffer-local scope when working with mappings.
- **Hook timing**: The hook system must respect `timeoutlen` - avoid breaking this mechanism.

## Testing Strategy

The project uses Plenary.nvim's busted-style testing framework. Tests should be placed in the `/tests/` directory. Currently, the test suite is minimal - when adding tests:

1. Create test files in `/tests/` matching the module structure
2. Use `describe()` and `it()` blocks
3. Run with the command shown above
4. CI automatically runs tests on push/PR

## Code Style

- **Indentation**: 2 spaces (enforced by stylua)
- **Line length**: 120 characters max
- **Lua standard**: lua51+vim (enforced by selene)
- **Naming**: snake_case for functions/variables, PascalCase for modules/classes
- **Documentation**: Use doc comments for public API functions

## File References

When discussing code locations, use the pattern `file_path:line_number` for easy navigation.
