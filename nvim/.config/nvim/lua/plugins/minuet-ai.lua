local model = 'qwen2.5-coder:3b'

vim.pack.add { 'https://github.com/milanglacier/minuet-ai.nvim' }

vim.keymap.set('n', '<leader>ta', '<cmd>Minuet virtualtext toggle<cr>', { desc = '[T]oggle [A]I ghost text' })

require('minuet').setup {
  virtualtext = {
    auto_trigger_ft = {},
    keymap = {
      -- accept whole completion
      accept = '<A-A>',
      -- accept one line
      accept_line = '<A-a>',
      -- accept n lines (prompts for number)
      -- e.g. "A-z 2 CR" will accept 2 lines
      accept_n_lines = '<A-z>',
      -- Cycle to prev completion item, or manually invoke completion
      -- (not <A-[>/<A-]>: Alt-[ sends ESC [, the start of an escape sequence, which is unreliable through tmux)
      prev = '<A-p>',
      -- Cycle to next completion item, or manually invoke completion
      next = '<A-n>',
      dismiss = '<A-e>',
    },
  },

  provider = 'openai_fim_compatible', -- Ollama's /v1/completions supports FIM
  n_completions = 1, -- one candidate is plenty (and cheaper) for a local model
  context_window = 2048, -- characters around the cursor; lower = faster
  request_timeout = 5, -- seconds
  throttle = 1000, -- ms between requests
  debounce = 400, -- ms to wait after typing stops
  notify = 'error',

  provider_options = {
    openai_fim_compatible = {
      name = 'Ollama',
      api_key = 'TERM', -- Ollama needs no key; this just has to be a set env var
      end_point = 'http://localhost:11434/v1/completions',
      model = model,
      optional = {
        max_tokens = 64,
        top_p = 0.9,
      },
    },
  },
}
