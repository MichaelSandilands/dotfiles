-- [[ Snippet Engine ]]

-- NOTE: You can also specify plugin using a version range for its git tag.
--  See `:help vim.version.range()` for more info
vim.pack.add { { src = 'https://github.com/L3MON4D3/LuaSnip', version = vim.version.range '2.*' } }
require('luasnip').setup {}

-- `friendly-snippets` contains a variety of premade snippets.
--    See the README about individual language/framework/plugin snippets:
--    https://github.com/rafamadriz/friendly-snippets
--
-- vim.pack.add { 'https://github.com/rafamadriz/friendly-snippets' }
-- require('luasnip.loaders.from_vscode').lazy_load()

vim.pack.add { 'https://github.com/ribru17/blink-cmp-spell' }

-- True in prose, false inside ``` fences or YAML front matter
local function in_prose()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local ok, node = pcall(vim.treesitter.get_node, { pos = { row - 1, math.max(col - 1, 0) } })
  if not ok or not node then return true end
  while node do
    local t = node:type()
    if t == 'fenced_code_block' or t == 'minus_metadata' then return false end
    node = node:parent()
  end
  return true
end

-- [[ Autocomplete Engine ]]
vim.pack.add { { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' } }
require('blink.cmp').setup {
  keymap = {
    -- 'default' (recommended) for mappings similar to built-in completions
    --   <c-y> to accept ([y]es) the completion.
    --    This will auto-import if your LSP supports it.
    --    This will expand snippets if the LSP sent a snippet.
    -- 'super-tab' for tab to accept
    -- 'enter' for enter to accept
    -- 'none' for no mappings
    --
    -- For an understanding of why the 'default' preset is recommended,
    -- you will need to read `:help ins-completion`
    --
    -- No, but seriously. Please read `:help ins-completion`, it is really good!
    --
    -- All presets have the following mappings:
    -- <tab>/<s-tab>: move to right/left of your snippet expansion
    -- <c-space>: Open menu or open docs if already open
    -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
    -- <c-e>: Hide menu
    -- <c-k>: Toggle signature help
    --
    -- See `:help blink-cmp-config-keymap` for defining your own keymap
    preset = 'default',

    -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
    --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
  },

  appearance = {
    -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
    -- Adjusts spacing to ensure icons are aligned
    nerd_font_variant = 'mono',
  },

  completion = {
    -- By default, you may press `<c-space>` to show the documentation.
    -- Optionally, set `auto_show = true` to show the documentation after a delay.
    documentation = { auto_show = false, auto_show_delay_ms = 500 },
  },

  sources = {
    default = { 'lsp', 'path', 'snippets' },
    -- Table/column completion from vim-dadbod-completion (plugins/dadbod.lua)
    per_filetype = {
      sql = { 'snippets', 'dadbod', 'buffer' },
      markdown = { 'lsp', 'path', 'snippets', 'spell' },
      quarto = { 'lsp', 'path', 'snippets', 'spell' },
    },
    providers = {
      dadbod = { name = 'Dadbod', module = 'vim_dadbod_completion.blink' },
      spell = {
        name = 'Spell',
        module = 'blink-cmp-spell',
        opts = { enable_in_context = in_prose },
      },
    },
  },

  -- Prebuilt Rust fuzzy matcher, downloaded for the installed release tag (works
  -- because blink.cmp is pinned to 1.*). Falls back to Lua with a warning.
  --  See `:help blink-cmp-config-fuzzy`
  fuzzy = { implementation = 'prefer_rust_with_warning' },

  snippets = { preset = 'luasnip' },

  -- Shows a signature help window while you type arguments for a function
  signature = { enabled = true },
}
