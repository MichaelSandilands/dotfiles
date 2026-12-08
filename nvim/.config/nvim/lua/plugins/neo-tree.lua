vim.pack.add {
  {
    src = 'https://github.com/nvim-neo-tree/neo-tree.nvim',
    version = vim.version.range '3',
  },
  -- dependencies
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
  -- icons come from mini.icons, which mocks nvim-web-devicons (see plugins/mini.lua)
}

vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle<cr>', { desc = 'File [E]xplorer' })

-- Hide the `~` filler lines below the tree (window-local, so other buffers keep theirs)
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-neo-tree-no-tildes', { clear = true }),
  pattern = 'neo-tree',
  callback = function() vim.opt_local.fillchars:append { eob = ' ' } end,
})

require('neo-tree').setup {
  close_if_last_window = true,
  popup_border_style = 'rounded',
  sources = { 'filesystem', 'buffers', 'git_status' },
  window = {
    position = 'left',
    width = 32,
    -- Neo-tree's default keys (? lists them: <cr>/o open, C close node,
    -- P preview, l focus preview, a add, d delete, r rename ...), except:
    mappings = {
      ['<space>'] = 'none', -- default is toggle_node, which would swallow the leader
    },
  },
  filesystem = {
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
    hijack_netrw_behavior = 'open_default', -- `nvim .` opens the tree instead of netrw
    filtered_items = {
      visible = false, -- hide_by_name entries are fully hidden (true would show them dimmed)
      hide_dotfiles = false, -- ...but dotfiles are shown as normal
      hide_gitignored = true,
      hide_by_name = { '.git', '__pycache__', '.ipynb_checkpoints', '.DS_Store' },
    },
  },
}
