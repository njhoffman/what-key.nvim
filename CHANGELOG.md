# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
