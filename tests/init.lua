-- Minimal init file for testing with Plenary

-- Disable user config
vim.o.loadplugins = false

-- Add the plugin to the runtimepath
vim.opt.rtp:prepend(".")

-- Add plenary to the runtimepath (assuming it's installed)
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/plenary.nvim")

-- Set up some basic options
vim.opt.swapfile = false
vim.opt.termguicolors = true

-- Ensure leaders are set
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Disable default plugins to avoid interference
vim.g.loaded_gzip = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_getscript = 1
vim.g.loaded_getscriptPlugin = 1
vim.g.loaded_vimball = 1
vim.g.loaded_vimballPlugin = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_logiPat = 1
vim.g.loaded_rrhelper = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
