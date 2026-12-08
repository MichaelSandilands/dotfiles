-- Build hooks for plugins that need a step after install/update.
--
-- This must be required before the very first vim.pack.add(): when a lockfile is
-- present, that first call installs every plugin in it at once, and only hooks
-- registered by then will fire (see `:help vim.pack-lockfile`).
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('user-pack-hooks', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind == 'delete' then return end

    if name == 'nvim-treesitter' then
      -- On install the plugin isn't loaded yet, so :TSUpdate doesn't exist without this.
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
    elseif name == 'molten-nvim' then
      -- Replaces lazy.nvim's `build = ":UpdateRemotePlugins"`.
      if not ev.data.active then vim.cmd.packadd 'molten-nvim' end
      -- :UpdateRemotePlugins comes from Neovim's own plugin/rplugin.vim, which isn't
      -- sourced yet while init.lua runs (e.g. installing from the lockfile on a new
      -- machine), so wait until startup has finished.
      if vim.v.vim_did_enter == 1 then
        vim.cmd 'UpdateRemotePlugins'
      else
        vim.api.nvim_create_autocmd('VimEnter', { once = true, command = 'UpdateRemotePlugins' })
      end
    elseif name == 'telescope-fzf-native.nvim' then
      -- The lockfile installs this even where telescope.lua skips it, so check for make here too
      -- (vim.system throws if the executable is missing).
      if vim.fn.executable 'make' ~= 1 then
        vim.notify('telescope-fzf-native: `make` not found, skipping build', vim.log.levels.WARN)
        return
      end
      local result = vim.system({ 'make' }, { cwd = ev.data.path }):wait()
      if result.code ~= 0 then
        vim.notify('telescope-fzf-native: make failed:\n' .. (result.stderr or ''), vim.log.levels.ERROR)
      end
    end
  end,
})
