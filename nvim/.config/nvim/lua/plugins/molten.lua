vim.pack.add { 'https://github.com/3rd/image.nvim' }

require('image').setup {
  backend = 'kitty', -- Kitty will provide the best experience, but you need a compatible terminal
  integrations = { markdown = { enabled = false } }, -- do whatever you want with image.nvim's integrations
  max_width = 100, -- tweak to preference
  max_height = 12, -- ^
  max_height_window_percentage = math.huge, -- this is necessary for a good experience
  max_width_window_percentage = math.huge,
  window_overlap_clear_enabled = true,
  window_overlap_clear_ft_ignore = { 'blink-cmp-menu', 'blink-cmp-documentation', 'blink-cmp-signature', '' },
}

-- The `:UpdateRemotePlugins` build hook lives in plugins/hooks.lua.

-- Replaces `init = function() ... end`: globals molten reads when it loads
vim.g.molten_output_win_max_height = 20
-- I find auto open annoying, keep in mind setting this option will require setting
-- a keybind for `:noautocmd MoltenEnterOutput` to open the output again
vim.g.molten_auto_open_output = false

-- this guide will be using image.nvim
-- Don't forget to setup and install the plugin if you want to view image outputs
vim.g.molten_image_provider = 'image.nvim'

-- optional, I like wrapping. works for virt text and the output window
vim.g.molten_wrap_output = true

-- Output as virtual text. Allows outputs to always be shown, works with images, but can
-- be buggy with longer images
vim.g.molten_virt_text_output = true

-- this will make it so the output shows up below the \`\`\` cell delimiter
vim.g.molten_virt_lines_off_by_1 = true

vim.keymap.set('n', '<localleader>me', ':MoltenEvaluateOperator<CR>', { desc = 'evaluate operator', silent = true })
vim.keymap.set('n', '<localleader>mo', ':noautocmd MoltenEnterOutput<CR>', { desc = 'open output window', silent = true })
vim.keymap.set('n', '<localleader>mr', ':MoltenReevaluateCell<CR>', { desc = 're-eval cell', silent = true })
vim.keymap.set('v', '<localleader>mr', ':<C-u>MoltenEvaluateVisual<CR>gv', { desc = 'execute visual selection', silent = true })
vim.keymap.set('n', '<localleader>mh', ':MoltenHideOutput<CR>', { desc = 'close output window', silent = true })
vim.keymap.set('n', '<localleader>md', ':MoltenDelete<CR>', { desc = 'delete Molten cell', silent = true })

-- if you work with html outputs:
vim.keymap.set('n', '<localleader>mx', ':MoltenOpenInBrowser<CR>', { desc = 'open output in browser', silent = true })
-- Replaces `version = "^1.0.0"`
vim.pack.add {
  { src = 'https://github.com/benlubas/molten-nvim', version = vim.version.range '^1.0.0' },
}

-- automatically import output chunks from a jupyter notebook
-- tries to find a kernel that matches the kernel in the jupyter notebook
-- falls back to a kernel that matches the name of the active venv (if any)
local imb = function(e) -- init molten buffer
  vim.schedule(function()
    local kernels = vim.fn.MoltenAvailableKernels()
    local try_kernel_name = function()
      local f = assert(io.open(e.file, 'r'))
      local content = f:read 'a'
      f:close()
      return vim.json.decode(content)['metadata'].kernelspec.name
    end
    local ok, kernel_name = pcall(try_kernel_name)
    if not ok or not vim.tbl_contains(kernels, kernel_name) then
      kernel_name = nil
      local venv = os.getenv 'VIRTUAL_ENV' or os.getenv 'CONDA_PREFIX'
      if venv ~= nil then
        local name = vim.fn.fnamemodify(venv, ':t')
        -- project/.venv -> "project", so register kernels with --name <project>
        if name == '.venv' or name == 'venv' then name = vim.fn.fnamemodify(venv, ':h:t') end
        kernel_name = name
      end
    end
    if kernel_name ~= nil and vim.tbl_contains(kernels, kernel_name) then vim.cmd(('MoltenInit %s'):format(kernel_name)) end
    vim.cmd 'MoltenImportOutput'
  end)
end

local molten_augroup = vim.api.nvim_create_augroup('user-molten', { clear = true })

-- automatically import output chunks from a jupyter notebook
vim.api.nvim_create_autocmd('BufAdd', {
  group = molten_augroup,
  pattern = { '*.ipynb' },
  callback = imb,
})

-- we have to do this as well so that we catch files opened like nvim ./hi.ipynb
vim.api.nvim_create_autocmd('BufEnter', {
  group = molten_augroup,
  pattern = { '*.ipynb' },
  callback = function(e)
    if vim.api.nvim_get_vvar 'vim_did_enter' ~= 1 then imb(e) end
  end,
})

-- automatically export output chunks to a jupyter notebook on write
vim.api.nvim_create_autocmd('BufWritePost', {
  group = molten_augroup,
  pattern = { '*.ipynb' },
  callback = function()
    if require('molten.status').initialized() == 'Molten' then vim.cmd 'MoltenExportOutput!' end
  end,
})

-- change the configuration when editing a python file
vim.api.nvim_create_autocmd('BufEnter', {
  group = molten_augroup,
  pattern = '*.py',
  callback = function(e)
    if e.file:match '%.otter%.' then return end
    if require('molten.status').initialized() == 'Molten' then -- this is kinda a hack...
      vim.fn.MoltenUpdateOption('virt_lines_off_by_1', false)
      vim.fn.MoltenUpdateOption('virt_text_output', false)
    else
      vim.g.molten_virt_lines_off_by_1 = false
      vim.g.molten_virt_text_output = false
    end
  end,
})

-- Undo those config changes when we go back to a markdown or quarto file
vim.api.nvim_create_autocmd('BufEnter', {
  group = molten_augroup,
  pattern = { '*.qmd', '*.md', '*.ipynb' },
  callback = function(e)
    if e.file:match '%.otter%.' then return end
    if require('molten.status').initialized() == 'Molten' then
      vim.fn.MoltenUpdateOption('virt_lines_off_by_1', true)
      vim.fn.MoltenUpdateOption('virt_text_output', true)
    else
      vim.g.molten_virt_lines_off_by_1 = true
      vim.g.molten_virt_text_output = true
    end
  end,
})

-- Provide a command to create a blank new Python notebook
-- note: the metadata is needed for Jupytext to understand how to parse the notebook.
-- if you use another language than Python, you should change it in the template.
local default_notebook = [[
  {
    "cells": [
     {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        ""
      ]
     }
    ],
    "metadata": {
     "kernelspec": {
      "display_name": "Python 3",
      "language": "python",
      "name": "python3"
     },
     "language_info": {
      "codemirror_mode": {
        "name": "ipython"
      },
      "file_extension": ".py",
      "mimetype": "text/x-python",
      "name": "python",
      "nbconvert_exporter": "python",
      "pygments_lexer": "ipython3"
     }
    },
    "nbformat": 4,
    "nbformat_minor": 5
  }
]]

-- :NewNotebook <name> writes the template above to <name>.ipynb and opens it
local function new_notebook(filename)
  local path = filename:gsub('%.ipynb$', '') .. '.ipynb'
  if vim.uv.fs_stat(path) then
    vim.notify(path .. ' already exists', vim.log.levels.ERROR)
    return
  end
  local file = io.open(path, 'w')
  if file then
    file:write(default_notebook)
    file:close()
    vim.cmd('edit ' .. vim.fn.fnameescape(path))
  else
    vim.notify('Could not open ' .. path .. ' for writing', vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_user_command('NewNotebook', function(opts) new_notebook(opts.args) end, {
  nargs = 1,
  complete = 'file',
})
