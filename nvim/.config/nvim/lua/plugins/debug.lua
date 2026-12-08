-- debug.lua
--
-- Shows how to use the DAP plugin to debug your code.
--
-- Configured for Python (debugpy via mason-nvim-dap); add other adapters
-- to `ensure_installed` below as needed.

vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/jay-babu/mason-nvim-dap.nvim',
  'https://github.com/theHamsta/nvim-dap-virtual-text',
}

local dap = require 'dap'
local dapui = require 'dapui'

-- [[ Keymaps ]]
-- Everything lives under <leader>d, so nothing else is overridden.
-- <F5> is kept as the one familiar shortcut for start/continue.
local function map(lhs, rhs, desc, mode) vim.keymap.set(mode or 'n', lhs, rhs, { desc = 'Debug: ' .. desc }) end

map('<F5>', dap.continue, 'Start/Continue')

-- Session
map('<leader>dc', dap.continue, '[c]ontinue / start')
map('<leader>dl', dap.run_last, 'run [l]ast')
map('<leader>dC', dap.run_to_cursor, 'run to [C]ursor')
map('<leader>dp', dap.pause, '[p]ause')
map('<leader>dt', dap.terminate, '[t]erminate')

-- Stepping
map('<leader>di', dap.step_into, 'step [i]nto')
map('<leader>do', dap.step_over, 'step [o]ver')
map('<leader>dO', dap.step_out, 'step [O]ut')

-- Breakpoints
map('<leader>db', dap.toggle_breakpoint, 'toggle [b]reakpoint')
map('<leader>dB', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, 'conditional [B]reakpoint')
map('<leader>dL', function() dap.set_breakpoint(nil, nil, vim.fn.input 'Log message: ') end, '[L]og point')
map('<leader>dx', dap.clear_breakpoints, 'clear all breakpoints')

-- Inspecting
-- Toggle the UI to see the last session result, e.g. after an unhandled exception.
map('<leader>du', dapui.toggle, 'toggle [u]i')
map('<leader>de', dapui.eval, '[e]valuate expression', { 'n', 'x' })
map('<leader>dr', dap.repl.toggle, 'toggle [r]epl')

-- which-key group label (skipped if which-key isn't installed)
local ok, wk = pcall(require, 'which-key')
if ok then wk.add { { '<leader>d', group = '[d]ebug' } } end

require('mason-nvim-dap').setup {
  -- Makes a best effort to setup the various debuggers with
  -- reasonable debug configurations
  automatic_installation = true,

  -- You can provide additional configuration to the handlers,
  -- see mason-nvim-dap README for more information
  handlers = {},

  -- You'll need to check that you have the required things installed
  -- online, please don't ask me how to install them :)
  ensure_installed = {
    -- Update this to ensure that you have the debuggers for the langs you want
    'python',
  },
}

-- Dap UI setup
-- For more information, see |:help nvim-dap-ui|
---@diagnostic disable-next-line: missing-fields
dapui.setup {
  -- Set icons to characters that are more likely to work in every terminal.
  --    Feel free to remove or use ones that you like more! :)
  --    Don't feel like these are good choices.
  icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
  ---@diagnostic disable-next-line: missing-fields
  controls = {
    icons = {
      pause = '⏸',
      play = '▶',
      step_into = '⏎',
      step_over = '⏭',
      step_out = '⏮',
      step_back = 'b',
      run_last = '▶▶',
      terminate = '⏹',
      disconnect = '⏏',
    },
  },
}

-- Show each variable's current value next to the line that set it, while stopped in the debugger.
-- Toggle with :DapVirtualTextToggle.
require('nvim-dap-virtual-text').setup {}

dap.listeners.after.event_initialized['dapui_config'] = dapui.open
dap.listeners.before.event_terminated['dapui_config'] = dapui.close
dap.listeners.before.event_exited['dapui_config'] = dapui.close
