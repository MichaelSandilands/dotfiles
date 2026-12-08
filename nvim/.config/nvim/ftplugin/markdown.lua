if vim.bo.buftype ~= '' then return end
require('quarto').activate()
vim.opt_local.spell = true
