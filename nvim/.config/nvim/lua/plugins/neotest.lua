-- Run and debug tests from the editor (pytest, through neotest-python).
--
-- neotest-python finds the project's Python from $VIRTUAL_ENV (set by `uv run nvim`) or a
-- .venv folder in the project root, so tests run with the versions pinned in uv.lock.
-- Debugging uses the `python` adapter that mason-nvim-dap sets up in debug.lua.

vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim', -- dependency; don't rely on another module loading it first
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/nvim-neotest/neotest',
  'https://github.com/nvim-neotest/neotest-python',
}

local neotest = require 'neotest'

---@diagnostic disable-next-line: missing-fields
neotest.setup {
  adapters = {
    require 'neotest-python' {
      runner = 'pytest',
      dap = { justMyCode = false }, -- step into library code too when debugging
    },
  },
}

local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = 'Test: ' .. desc }) end

map('<leader>nn', function() neotest.run.run() end, 'run [n]earest')
map('<leader>nf', function() neotest.run.run(vim.fn.expand '%') end, 'run [f]ile')
map('<leader>na', function() neotest.run.run(vim.uv.cwd()) end, 'run [a]ll')
map('<leader>nl', function() neotest.run.run_last() end, 'run [l]ast')
map('<leader>nd', function() neotest.run.run { strategy = 'dap' } end, '[d]ebug nearest')
map('<leader>nx', function() neotest.run.stop() end, 'stop')
map('<leader>ns', function() neotest.summary.toggle() end, 'toggle [s]ummary')
map('<leader>no', function() neotest.output.open { enter = true } end, '[o]utput of nearest')
map('<leader>nO', function() neotest.output_panel.toggle() end, 'toggle [O]utput panel')

-- which-key group label (skipped if which-key isn't installed)
local ok, wk = pcall(require, 'which-key')
if ok then wk.add { { '<leader>n', group = '[n]eotest' } } end
