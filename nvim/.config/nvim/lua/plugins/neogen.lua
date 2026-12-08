-- Docstring skeletons from a function's or class's signature.
--
-- Put the cursor inside a function and press <leader>D: neogen writes the docstring's outline
-- (Args, Returns, Raises) and you fill in the sentences, jumping between the gaps with LuaSnip.
-- Google style matches the convention the project's ruff docstring rules check.

vim.pack.add { 'https://github.com/danymat/neogen' }

require('neogen').setup {
  snippet_engine = 'luasnip', -- the engine blink.cmp uses (autocomplete.lua)
  languages = {
    python = {
      template = {
        annotation_convention = 'google_docstrings', -- neogen's default, set here to record the choice
      },
    },
  },
}

vim.keymap.set('n', '<leader>D', function() require('neogen').generate() end, { desc = 'Generate [D]ocstring' })
