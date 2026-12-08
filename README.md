# dotfiles

Stow packages: `bash`, `git`, `kitty`, `lazygit`, `nvim`, `sqlfluff`, `starship`, `tmux`.

```sh
cd ~/dotfiles
stow bash git kitty lazygit nvim sqlfluff starship tmux
```

Stow won't overwrite real files, and a fresh install already has `~/.bashrc`.
Move it out of the way first (`mv ~/.bashrc ~/.bashrc.orig`), or run
`stow --adopt bash` and then `git diff` / `git checkout bash` to keep the repo's version.

## Things these configs need that aren't in the repo

- **Neovim 0.12+** (uses `vim.pack`). Plugins install from
`nvim/.config/nvim/nvim-pack-lock.json` on first start.
- **uv** for Python tools and environments. Tools install to `~/.local/bin`.
- **Python host for Neovim** at `~/.virtualenvs/neovim` (molten, remote plugins):

```sh
uv venv ~/.virtualenvs/neovim
uv pip install --python ~/.virtualenvs/neovim/bin/python \
  pynvim jupyter_client nbformat cairosvg pnglatex plotly kaleido pyperclip
```

- **jupytext** on `PATH` (`uv tool install jupytext`) for opening `.ipynb` files.
- **ImageMagick** (`magick` CLI) for image.nvim.
- **tree-sitter CLI 0.26.1+**, plus `tar` and `curl`, for nvim-treesitter (`main`
branch) to install parsers. Install the CLI from your package manager, not npm.
- **make** and a C compiler (telescope-fzf-native, treesitter parsers), **ripgrep**
(telescope live grep).
- **Node.js / npm** so Mason can install `markdownlint`. Mason also installs
basedpyright, lua_ls, stylua, ruff and debugpy.
- **Ollama** running locally with `ollama pull qwen2.5-coder:3b` (minuet AI completion).
- **A Nerd Font**: kitty is set to JetBrainsMono Nerd Font Mono.
- **tmux 3.2+**. TPM and its plugins install themselves on first start, except
tmux-fingers, which asks to download (or build) its binary the first time you use it.
- **fzf** for tmux-sessionx.
- **starship** on `PATH`, with your shell's init line (e.g.
`eval "$(starship init bash)"`).
- **stow**, **git** and **unzip** (Mason needs unzip for many packages).
- **quarto** CLI for `:QuartoPreview` (`<localleader>qp`).
- **lazygit** (tmux `prefix + g`) and **delta** (git pager).
- **sqlfluff dialect**: `sqlfluff/.config/sqlfluff/.sqlfluff` sets `dialect = ansi`.
Change it to the database you mostly use; a project `.sqlfluff` overrides it.
- **Python reference repo** at `~/ref/python-ref` for `<leader>fp` / `<leader>fP`
(path set in `nvim/.config/nvim/lua/plugins/telescope.lua`). Optional: without it the
maps just show a warning.
- **Python projects:** start Neovim with `uv run nvim` (or `uv run --env-file .env nvim`).
Mason's tools come last on Neovim's `PATH`, so the project's own ruff and mypy (from `.venv`)
are the ones the editor runs. mypy errors show through nvim-lint when mypy is in the project.
Tests run from the editor with neotest (`<leader>n`); neotest-python finds the project's `.venv`.
Python files are formatted on save with ruff. `<leader>D` writes a Google-style docstring skeleton
(neogen), and the debugger shows variable values inline (nvim-dap-virtual-text).
- Molten kernels are found by project name. In each uv project:

```sh
uv add --dev ipykernel
uv run python -m ipykernel install --user --name <project-folder-name>
```
