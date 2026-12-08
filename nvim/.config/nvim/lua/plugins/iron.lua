vim.pack.add { 'https://github.com/Vigemus/iron.nvim' }

local iron = require 'iron.core'
local view = require 'iron.view'
local common = require 'iron.fts.common'

iron.setup {
  config = {
    -- Whether a repl should be discarded or not
    scratch_repl = true,
    -- Your repl definitions come here
    repl_definition = {
      sh = {
        command = { 'bash' },
      },
      python = {
        command = { 'python3' }, -- or { "ipython", "--no-autoindent" }
        format = common.bracketed_paste_python,
        block_dividers = { '# %%', '#%%' },
        env = { PYTHON_BASIC_REPL = '1' }, -- needed for python3.13 and up
      },
    },
    -- Set the filetype of the REPL buffer to the language's filetype
    repl_filetype = function(bufnr, ft) return ft end,
    -- Send selections to the DAP repl if an nvim-dap session is running.
    dap_integration = true,
    -- How the repl window will be displayed
    repl_open_cmd = view.bottom(40),
  },

  keymaps = {
    -- REPL management
    toggle_repl = '<leader>ir',
    restart_repl = '<leader>iR',
    exit = '<leader>iq',
    clear = '<leader>ic',
    interrupt = '<leader>ii',
    cr = '<leader>i<cr>',

    -- Sending code
    send_motion = '<leader>is', -- operator: <leader>is + motion, e.g. <leader>isip
    visual_send = '<leader>is',
    send_line = '<leader>il',
    send_paragraph = '<leader>ip',
    send_until_cursor = '<leader>iu',
    send_file = '<leader>iF',
    send_code_block = '<leader>ib',
    send_code_block_and_move = '<leader>in',

    -- Marks
    mark_motion = '<leader>im',
    mark_visual = '<leader>im',
    send_mark = '<leader>iM',
    remove_mark = '<leader>id',
  },
  -- If the highlight is on, you can change how it looks
  -- For the available options, check nvim_set_hl
  highlight = {
    italic = true,
  },
  ignore_blank_lines = true, -- ignore blank lines when sending visual select lines
}

-- iron also has a list of commands, see :h iron-commands for all available commands
vim.keymap.set('n', '<leader>if', '<cmd>IronFocus<cr>', { desc = 'Iron: [f]ocus repl' })
vim.keymap.set('n', '<leader>ih', '<cmd>IronHide<cr>', { desc = 'Iron: [h]ide repl' })

-- which-key group label (skipped if which-key isn't installed)
local ok, wk = pcall(require, 'which-key')
if ok then wk.add { { '<leader>i', group = '[i]ron repl', mode = { 'n', 'x' } } } end
