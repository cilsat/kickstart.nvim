-- Plugins scoped to a single filetype.
return {
  {
    'meanderingprogrammer/render-markdown.nvim',
    version = '*',
    ft = { 'markdown' },
    opts = {
      completions = { blink = { enabled = true } },
    },
  },
  -- Browser preview of the rendered file, for what render-markdown cannot draw
  -- in a buffer, such as mermaid diagrams. Built with deno, since there is no node.
  {
    'toppair/peek.nvim',
    ft = { 'markdown' },
    build = 'deno task --quiet build:fast',
    config = function()
      local peek = require 'peek'
      peek.setup { app = 'browser', theme = 'dark' }
      vim.api.nvim_create_user_command('PeekOpen', peek.open, {})
      vim.api.nvim_create_user_command('PeekClose', peek.close, {})
    end,
  },
  -- Tabular view for CSV/TSV files, rendered with virtual text so the file on
  -- disk is never reformatted.
  {
    'hat0uma/csvview.nvim',
    ft = { 'csv', 'tsv' },
    cmd = { 'CsvViewEnable', 'CsvViewDisable', 'CsvViewToggle' },
    opts = {
      view = { display_mode = 'border' },
      parser = { comments = { '#', '//' } },
      keymaps = {
        textobject_field_inner = { 'if', mode = { 'o', 'x' } },
        textobject_field_outer = { 'af', mode = { 'o', 'x' } },
        jump_next_field_end = { '<Tab>', mode = { 'n', 'v' } },
        jump_prev_field_end = { '<S-Tab>', mode = { 'n', 'v' } },
        jump_next_row = { '<Enter>', mode = { 'n', 'v' } },
        jump_prev_row = { '<S-Enter>', mode = { 'n', 'v' } },
      },
    },
    config = function(_, opts)
      local csvview = require 'csvview'
      csvview.setup(opts)

      local function enable(bufnr)
        if not csvview.is_enabled(bufnr) then
          csvview.enable(bufnr)
        end
      end

      -- Auto-enable for every csv/tsv buffer opened from now on.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('csvview-auto-enable', { clear = true }),
        pattern = { 'csv', 'tsv' },
        desc = 'Enable csvview for tabular files',
        callback = function(args)
          enable(args.buf)
        end,
      })

      -- The FileType event that lazy-loaded this plugin has already fired, so
      -- enable the buffer that triggered it too.
      if vim.tbl_contains({ 'csv', 'tsv' }, vim.bo.filetype) then
        enable(0)
      end
    end,
  },
}
