vim.pack.add { 'https://github.com/hat0uma/csvview.nvim' }
require('csvview').setup()

vim.keymap.set('n', '<leader>tc', '<cmd>CsvViewToggle<cr>', { desc = '[T]oggle [C]SV column view' })
