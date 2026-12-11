# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.1] - 2026-12-11

### Fixed
- The plugin loads without a `logger` module in the user's config; warnings and errors still show as notifications

## [0.3.0] - 2026-10-19

### Added
- List view UI enhancements: redesigned header with mode, centered title and item count, right-aligned groups
- Custom scrollbar for the list view that tracks scrolling, with header updates on scroll
- `lua/what-key/health.lua` so `:checkhealth what-key` uses Neovim's Lua health discovery
- Tests for `add()` v2 spec translation, multi-mode registration and the health check

### Changed
- `:checkhealth what_key` is now `:checkhealth what-key`

### Fixed
- `add()` crashed when a mapping had no `icon` or `desc`, only queued the last mapping, and dropped `rhs`, `group` and keymap options
- `register()` with a list of modes shared one opts table, so every queued entry got the last mode
- Health check called an undefined `update_keymaps` and the removed `health#report_warn`
- Header transparency, border gaps, group alignment and scrollbar sync in the list view
- Removed hard dependencies on `vim.dbglog` and nvim-scrollview in the startup and list view paths
- Flaky performance tests and an incorrect `Tree:path()` test expectation

### Removed
- `autoload/health/what_key.vim` (replaced by `lua/what-key/health.lua`)

## [0.2.0] - 2025-01-XX

### Added
- Comprehensive testing infrastructure using Plenary.nvim
- Unit tests for core modules (util, tree, config)
- Integration tests for main plugin workflows
- Test documentation in tests/README.md
- CLAUDE.md for AI assistant integration
- Documentation specifications in doc/specs/

### Changed
- **BREAKING**: Replaced deprecated `vim.api.nvim_command()` with `vim.cmd()`
- **BREAKING**: Replaced deprecated `nvim_buf_add_highlight()` with `nvim_buf_set_extmark()`
- **BREAKING**: Replaced deprecated `nvim_buf_set_keymap()/nvim_set_keymap()` with `vim.keymap.set()`
- Updated keymap detection to use modern `vim.keymap.get()` (Neovim 0.9+) with fallback to `vim.fn.maparg()`
- Improved code formatting with stylua
- Enhanced error handling and logging

### Removed
- Unused utility functions: `M.without()`, `M.count()`, `M.is_empty()`, `M.ctrlkey()`
- Unused plugin functions: `M.launch_wk()`, `M.toggle_background()`
- Large blocks of commented-out code in onkey.lua and other modules
- Deprecated function implementations

### Fixed
- Compatibility with latest Neovim API (0.9+)
- Modern keymap and highlight APIs

### Technical Debt
- Cleaned up extensive commented-out code blocks
- Removed dead code and unused imports
- Improved code organization and maintainability

## [0.1.0] - Previous Version

Initial version with core functionality.
