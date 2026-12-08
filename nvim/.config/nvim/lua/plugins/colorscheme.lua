vim.pack.add {
  { src = 'https://github.com/sainnhe/everforest', version = 'master' },
}

vim.o.background = 'dark'
vim.g.everforest_background = 'hard'
vim.g.everforest_transparent_background = 1
vim.g.everforest_better_performance = 1
vim.g.everforest_enable_italic = 1

vim.cmd.colorscheme 'everforest'
