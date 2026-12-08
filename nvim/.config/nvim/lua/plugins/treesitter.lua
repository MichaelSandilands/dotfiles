-- [[ Configure Treesitter ]]
--  The :TSUpdate build hook lives in plugins/hooks.lua.
--  Used to highlight, edit, and navigate code
--
--  See `:help nvim-treesitter-intro`

-- NOTE: You can also specify a branch or a specific commit
vim.pack.add {
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

-- Ensure basic parsers are installed
local parsers = {
  'bash',
  'c',
  'diff',
  'gitcommit',
  'git_rebase',
  'gitignore',
  'gitattributes',
  'html',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'r',
  'regex',
  'sql',
  'toml',
  'vim',
  'vimdoc',
  'yaml',
}

require('nvim-treesitter').install(parsers)

---@param buf integer
---@param language string
local function treesitter_try_attach(buf, language)
  -- Check if the buffer is valid (might not be after install completes)
  if not vim.api.nvim_buf_is_valid(buf) then return end

  -- Check if a parser exists and load it
  if not vim.treesitter.language.add(language) then return end

  -- Enable syntax highlighting and other treesitter features
  vim.treesitter.start(buf, language)

  -- Enable treesitter based folds
  -- For more info on folds see `:help folds`
  -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  -- vim.wo.foldmethod = 'expr'

  -- Check if treesitter indentation is available for this language, and if so enable it
  -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

  -- Enable treesitter based indentation
  -- (vim.bo[buf], not vim.bo: after an async install the current buffer may be a different one)
  if has_indent_query then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-treesitter-attach', { clear = true }),
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

    if vim.tbl_contains(installed_parsers, language) then
      -- Enable the parser if it is already installed
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
      require('nvim-treesitter').install(language):await(function() treesitter_try_attach(buf, language) end)
    else
      -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
      treesitter_try_attach(buf, language)
    end
  end,
})

-- [[ Treesitter textobjects ]]
-- On the main branch, textobjects doesn't create mappings from config; you map them yourself.
require('nvim-treesitter-textobjects').setup {
  select = {
    lookahead = true, -- jump forward to the next textobject if the cursor isn't on one
  },
  move = {
    set_jumps = false, -- don't add cell jumps to the jumplist
  },
}

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user-quarto-code-cells', { clear = true }),
  pattern = { 'markdown', 'quarto' },
  callback = function(ev)
    local select = require 'nvim-treesitter-textobjects.select'
    local move = require 'nvim-treesitter-textobjects.move'
    local swap = require 'nvim-treesitter-textobjects.swap'

    local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc }) end

    -- Move between cells
    map({ 'n', 'x', 'o' }, ']x', function() move.goto_next_start('@code_cell.inner', 'textobjects') end, 'next code block')
    map({ 'n', 'x', 'o' }, '[x', function() move.goto_previous_start('@code_cell.inner', 'textobjects') end, 'previous code block')

    -- Select cells
    map({ 'x', 'o' }, 'ix', function() select.select_textobject('@code_cell.inner', 'textobjects') end, 'in block')
    map({ 'x', 'o' }, 'ax', function() select.select_textobject('@code_cell.outer', 'textobjects') end, 'around block')

    -- Swap cells (only works between cells under the same markdown header)
    map('n', '<localleader>xl', function() swap.swap_next '@code_cell.outer' end, 'swap with next block')
    map('n', '<localleader>xh', function() swap.swap_previous '@code_cell.outer' end, 'swap with previous block')

    -- which-key group label (skipped if which-key isn't installed)
    local ok, wk = pcall(require, 'which-key')
    if ok then wk.add { { '<localleader>x', group = 'code cell [x]', buffer = ev.buf } } end
  end,
})
