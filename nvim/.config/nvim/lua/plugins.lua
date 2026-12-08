-- Load order matters:
--   1. hooks first: build hooks must exist before the first vim.pack.add()
--   2. colorscheme, then which-key (other modules register groups with it)
--   3. lspconfig before debug: it runs mason.setup(), which mason-nvim-dap needs first

require 'plugins.hooks'
require 'plugins.colorscheme'
require 'plugins.which-key'
require 'plugins.autocomplete'
require 'plugins.autopairs'
require 'plugins.conform'
require 'plugins.lspconfig'
require 'plugins.debug'
require 'plugins.neotest' -- after debug: its debug mode uses the python adapter set up there
require 'plugins.gitsigns'
require 'plugins.guess-indent'
require 'plugins.indent-blankline'
require 'plugins.iron'
require 'plugins.jupytext'
require 'plugins.lint'
require 'plugins.mini'
require 'plugins.minuet-ai'
require 'plugins.molten'
require 'plugins.neo-tree'
require 'plugins.neogen' -- after autocomplete: places docstrings with LuaSnip
require 'plugins.quarto'
require 'plugins.tmux'
require 'plugins.todo-comments'
require 'plugins.telescope'
require 'plugins.treesitter'
require 'plugins.dadbod'
require 'plugins.csvview'
require 'plugins.render-markdown'
