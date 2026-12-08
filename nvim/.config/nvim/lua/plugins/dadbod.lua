vim.pack.add {
  'https://github.com/tpope/vim-dadbod',
  'https://github.com/kristijanhusak/vim-dadbod-ui',
  'https://github.com/kristijanhusak/vim-dadbod-completion',
}

vim.g.db_ui_use_nerd_fonts = vim.g.have_nerd_font and 1 or 0

vim.keymap.set('n', '<leader>td', '<cmd>DBUIToggle<cr>', { desc = '[T]oggle [D]atabase UI' })
