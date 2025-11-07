-- Minimal init file for testing with Plenary

-- Add the plugin to the runtimepath
vim.opt.rtp:append(".")

-- Add plenary to the runtimepath (assuming it's installed)
vim.opt.rtp:append(vim.fn.stdpath("data") .. "/lazy/plenary.nvim")

-- Set up some basic options
vim.opt.swapfile = false
vim.opt.termguicolors = true

-- Ensure leaders are set
vim.g.mapleader = " "
vim.g.maplocalleader = ","
