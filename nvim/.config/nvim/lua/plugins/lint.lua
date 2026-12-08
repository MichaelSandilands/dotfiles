-- Linting

vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'
lint.linters_by_ft = {
  markdown = { 'markdownlint' }, -- Make sure to install `markdownlint` via mason / npm
  sql = { 'sqlfluff' }, -- dialect comes from ~/.config/sqlfluff/.sqlfluff (sqlfluff package)
  -- mypy from the project's .venv (start Neovim with `uv run nvim`), reading its settings
  -- from pyproject.toml, so the editor shows the same type errors as pre-commit and CI.
  -- Skipped where no mypy is on PATH, rather than warning in every Python buffer.
  -- mypy checks the saved file, so its errors update when you write the buffer.
  python = vim.fn.executable 'mypy' == 1 and { 'mypy' } or {},
}

-- Create autocommand which carries out the actual linting
-- on the specified events.
local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    -- Only run the linter in buffers that you can modify in order to
    -- avoid superfluous noise, notably within the handy LSP pop-ups that
    -- describe the hovered symbol using Markdown.
    if vim.bo.modifiable then lint.try_lint() end
  end,
})

vim.keymap.set('n', '<leader>l', function() lint.try_lint() end, { desc = '[L]int buffer' })
