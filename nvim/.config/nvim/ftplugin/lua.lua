-- Match .stylua.toml (2 spaces) so new Lua files don't start at the global 4.
-- guess-indent still adjusts existing files that use something else.
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2
