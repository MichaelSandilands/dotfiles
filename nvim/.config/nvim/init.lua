-- init.lua
vim.loader.enable() -- first, so every later require() gets cached

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

require 'options'
require 'keymaps'
require 'plugins'
