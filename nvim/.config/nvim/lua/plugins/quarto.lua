vim.pack.add {
  'https://github.com/jmbuhr/otter.nvim',
  'https://github.com/quarto-dev/quarto-nvim',
}

require('quarto').setup {
  debug = false,
  closePreviewOnExit = true,
  lspFeatures = {
    enabled = true,
    -- 'all' rather than 'curly': jupytext writes plain ```python fences, not ```{python}
    chunks = 'all',
    languages = { 'r', 'python', 'julia', 'bash', 'html' },
    diagnostics = {
      enabled = true,
      triggers = { 'BufWritePost' },
    },
    completion = {
      enabled = true,
    },
  },
  codeRunner = {
    enabled = true,
    default_method = 'molten', -- "molten", "slime", "iron" or <function>
    ft_runners = {}, -- filetype to runner, ie. `{ python = "molten" }`.
    -- Takes precedence over `default_method`
    never_run = { 'yaml' }, -- filetypes which are never sent to a code runner
  },
}

-- [[ Keymaps ]]
-- Buffer-local <localleader> mappings, active in quarto and markdown files
-- (jupytext opens .ipynb notebooks as markdown).
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-quarto-keymaps', { clear = true }),
  pattern = { 'quarto', 'markdown' },
  callback = function(ev)
    local quarto = require 'quarto'

    local function map(lhs, rhs, desc) vim.keymap.set('n', '<localleader>' .. lhs, rhs, { buffer = ev.buf, desc = desc }) end

    map('qa', '<cmd>QuartoActivate<cr>', '[a]ctivate')
    map('qe', require('otter').export, '[e]xport')
    map('qh', ':QuartoHelp ', '[h]elp') -- leaves the cmdline open for a topic
    map('qp', quarto.quartoPreview, '[p]review')
    map('qu', quarto.quartoUpdatePreview, '[u]pdate preview')
    map('qq', quarto.quartoClosePreview, '[q]uiet preview')

    map('rc', '<cmd>QuartoSend<cr>', 'run [c]ell')
    map('rl', '<cmd>QuartoSendLine<cr>', 'run [l]ine')
    map('ra', '<cmd>QuartoSendAll<cr>', 'run [a]ll')
    map('rb', '<cmd>QuartoSendBelow<cr>', 'run [b]elow')
    map('rr', '<cmd>QuartoSendAbove<cr>', 'to cu[r]sor')

    -- which-key group labels (skipped if which-key isn't installed)
    local ok, wk = pcall(require, 'which-key')
    if ok then wk.add {
      { '<localleader>q', group = '[q]uarto', buffer = ev.buf },
      { '<localleader>r', group = '[r]un', buffer = ev.buf },
    } end
  end,
})
