-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.o.number = true
vim.o.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.o.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.o.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.o.breakindent = true

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.o.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250

-- Decrease mapped sequence wait time
vim.o.timeoutlen = 300

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.splitkeep = 'screen'

-- Let treesitter win over LSP semantic tokens, which are coarser for some servers
vim.hl.priorities.semantic_tokens = 95

-- Sets how neovim will display certain whitespace characters in the editor.
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.fillchars = { diff = '╱' }

-- Preview substitutions live, as you type!
vim.o.inccommand = 'split'

-- Show which line your cursor is on
vim.o.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 10

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
-- See `:help 'confirm'`
vim.o.confirm = true

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Custom w/b motions that stop at underscores
vim.keymap.set('n', 'w', function()
  vim.fn.search('\\<\\|_', 'W')
end, { noremap = true })
vim.keymap.set('n', 'b', function()
  vim.fn.search('\\<\\|_', 'bW')
end, { noremap = true })

-- f/F search instead of char-jump: home-row `/`. Normal mode ONLY, so that
-- operator-pending and visual `f` (df, ct) vf") keep the native char motion.
vim.keymap.set('n', 'f', '/', { desc = 'Search forward' })
vim.keymap.set('n', 'F', '?', { desc = 'Search backward' })

-- j/k on wrapped lines
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { noremap = true, expr = true, silent = true })
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { noremap = true, expr = true, silent = true })

-- Windows and tabs
vim.keymap.set('n', '<leader>w', '<cmd>q', { desc = 'Delete [w]indow' })
vim.keymap.set('n', '<leader>|', '<cmd>vs<CR><leader>e', { desc = 'Split vertically' })

-- Yank full/relative/path of current buffer
vim.keymap.set('n', '<leader>yp', function()
  vim.fn.setreg('+', vim.fn.expand '%:p')
end, { desc = 'Yank full file [p]ath' })

vim.keymap.set('n', '<leader>yr', function()
  vim.fn.setreg('+', vim.fn.expand '%')
end, { desc = 'Yank [r]elative file path' })

vim.keymap.set('n', '<leader>yf', function()
  vim.fn.setreg('+', vim.fn.expand '%:t')
end, { desc = 'Yank [f]ilename' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Automatically resize splits on vim resize
vim.api.nvim_create_autocmd('VimResized', {
  desc = 'Resize splits when vim is resized',
  group = vim.api.nvim_create_augroup('kickstart-resize-splits', { clear = true }),
  pattern = '*',
  command = 'wincmd =',
})

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
require('lazy').setup({
  { -- Detect tabstop and shiftwidth automatically
    'NMAC427/guess-indent.nvim',
    opts = {},
  },

  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VimEnter', -- Sets the loading event to 'VimEnter'
    opts = {
      -- delay between pressing a key and opening which-key (milliseconds)
      -- this setting is independent of vim.o.timeoutlen
      delay = 200,
      icons = {
        -- set icon mappings to true if you have a Nerd Font
        mappings = vim.g.have_nerd_font,
        -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
        -- default which-key.nvim defined Nerd Font icons, otherwise define a string table
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- Document existing key chains
      spec = {
        { '<leader>c', group = '[C]ode' },
        { '<leader>g', group = '[G]it', mode = { 'n', 'v' } },
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
      },
    },
  },

  { -- Fuzzy Finder (files, lsp, etc)
    'ibhagwan/fzf-lua',
    event = 'VimEnter',
    dependencies = {
      -- Useful for getting pretty icons, but requires a Nerd Font.
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      local fzf = require 'fzf-lua'
      fzf.setup {
        'ivy', -- bottom-docked, borderless; see fzf-lua/profiles/ivy.lua
        winopts = {
          -- ivy is full-height by default; dock it to a bottom strip instead.
          height = 0.4,
          -- ivy is a float, and floats get a dimming backdrop (default 60) that
          -- darkens the buffers behind it. The old `split` layout never got one
          -- (see fzf-lua/win.lua set_backdrop), so disable it to match.
          backdrop = 80,
          preview = {
            -- ivy previews vertically (up:60%), which leaves very little room
            -- for the list in a short strip. Put the preview on the right.
            layout = 'horizontal',
            horizontal = 'right:50%',
          },
        },
        files = {
          fd_opts = [[--color=never --type f --type l --exclude .git --exclude node_modules --exclude .venv]],
        },
        grep = {
          -- --threads=6 matches the M-series performance-core count; rg's default
          -- heuristic (timed like --threads=12) was ~3x slower on a 10k-file repo.
          rg_opts = [[--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --threads=6 ]] .. [[-g "!.git" -g "!node_modules" -g "!.venv" -e]],
        },
        lsp = {
          -- Always show the picker, even for a single result, so definitions
          -- can be read in the preview without opening (and keeping) a buffer.
          jump1 = false,
        },
        keymap = {
          builtin = { ['<C-l>'] = 'focus-preview' },
        },
      }

      fzf.register_ui_select()

      vim.api.nvim_create_autocmd('WinEnter', {
        group = vim.api.nvim_create_augroup('fzf-lua-preview-focus', { clear = true }),
        callback = function()
          local win = require('fzf-lua.win').__SELF()
          if not win or vim.api.nvim_get_current_win() ~= win.preview_winid then
            return
          end
          vim.keymap.set('n', '<C-h>', function()
            if vim.api.nvim_win_is_valid(win.fzf_winid) then
              vim.api.nvim_set_current_win(win.fzf_winid)
              vim.cmd 'startinsert'
            end
          end, { buffer = 0, nowait = true })
          vim.keymap.set('n', '<Esc>', function()
            local chan = vim.bo[win.fzf_bufnr].channel
            if chan and chan > 0 then
              vim.api.nvim_chan_send(chan, '\27')
            end
          end, { buffer = 0, nowait = true })
        end,
      })

      vim.keymap.set('n', '<leader>sc', fzf.commands, { desc = 'search [c]ommands' })
      vim.keymap.set('n', '<leader>sC', fzf.command_history, { desc = 'search [C]ommand history' })
      vim.keymap.set('n', '<leader>sh', fzf.helptags, { desc = 'search [h]elp' })
      vim.keymap.set('n', '<leader>sk', fzf.keymaps, { desc = 'search [k]eymaps' })
      vim.keymap.set('n', '<leader>e', fzf.files, { desc = '[e]xplore files' })
      vim.keymap.set('n', '<leader>ss', fzf.builtin, { desc = 'search [s]elect FzfLua' })
      vim.keymap.set('n', '<leader>sw', fzf.grep_cword, { desc = 'search current [w]ord' })
      vim.keymap.set('n', '<leader>f', fzf.live_grep, { desc = 'search in [f]iles' })
      vim.keymap.set('n', '<leader>sd', fzf.diagnostics_workspace, { desc = 'search [d]iagnostics' })
      vim.keymap.set('n', '<leader>sr', fzf.resume, { desc = 'search [r]esume' })
      vim.keymap.set('n', '<leader>s.', fzf.oldfiles, { desc = 'search recent files ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', fzf.buffers, { desc = 'find existing buffers' })

      -- Fuzzily search the current buffer, without a preview pane
      vim.keymap.set('n', '<leader>/', function()
        fzf.blines { winopts = { preview = { hidden = true } } }
      end, { desc = '[/] Fuzzily search in current buffer' })

      -- Search across the lines of every open buffer
      vim.keymap.set('n', '<leader>s/', function()
        fzf.lines { prompt = 'Open Buffer Lines> ' }
      end, { desc = '[S]earch [/] in Open Files' })

      -- Shortcut for searching your Neovim configuration files
      vim.keymap.set('n', '<leader>sn', function()
        fzf.files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  -- LSP Plugins
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    event = 'VeryLazy',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      -- NOTE: `opts = {}` is the same as calling `require('mason').setup({})`
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      { 'j-hui/fidget.nvim', opts = {} },

      -- Allows extra capabilities provided by blink.cmp
      'saghen/blink.cmp',
    },
    config = function()
      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>cn', vim.lsp.buf.rename, 'Re[N]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, 'Code [A]ctions', { 'n', 'x' })

          -- Find references for the word under your cursor.
          map('gr', require('fzf-lua').lsp_references, '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gi', require('fzf-lua').lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('gd', function()
            vim.lsp.buf.definition {
              on_list = function(res)
                local items = res.items
                local cur = vim.fs.normalize(vim.api.nvim_buf_get_name(0))
                if #items == 1 and vim.fs.normalize(items[1].filename) == cur then
                  vim.cmd "normal! m'"
                  vim.api.nvim_win_set_cursor(0, { items[1].lnum, items[1].col - 1 })
                else
                  require('fzf-lua').lsp_definitions()
                end
              end,
            }
          end, '[G]oto [D]efinition')

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('<leader>cD', require('fzf-lua').lsp_document_symbols, 'Open [D]ocument Symbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('<leader>cW', require('fzf-lua').lsp_live_workspace_symbols, 'Open [W]orkspace Symbols')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('grt', require('fzf-lua').lsp_typedefs, '[G]oto [T]ype Definition')

          -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer some lsp support methods only in specific files
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          --    See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          -- The following code creates a keymap to toggle inlay hints in your
          -- code, if the language server you are using supports them
          --
          -- This may be unwanted, since they displace some of your code
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      -- Diagnostic Config
      -- See :help vim.diagnostic.Opts
      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            local diagnostic_message = {
              [vim.diagnostic.severity.ERROR] = diagnostic.message,
              [vim.diagnostic.severity.WARN] = diagnostic.message,
              [vim.diagnostic.severity.INFO] = diagnostic.message,
              [vim.diagnostic.severity.HINT] = diagnostic.message,
            }
            return diagnostic_message[diagnostic.severity]
          end,
        },
      }

      vim.keymap.set('n', '<leader>tv', function()
        local cfg = vim.diagnostic.config()
        vim.diagnostic.config { virtual_text = not cfg.virtual_text }
      end, { desc = 'Toggle diagnostic virtual text' })

      -- Enable the following language servers
      local servers = {
        clangd = {},
        -- gopls = {},
        -- rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`ts_ls`) will work just fine
        -- ts_ls = {},
        --
        lua_ls = {
          -- cmd = { ... },
          -- filetypes = { ... },
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
        -- pyrefly = {
        --   cmd = { 'uvx pyrefly lsp' },
        -- },
        -- ty = {},
      }

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- Used to format Lua code
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- mason-lspconfig v2 enables every mason-installed server itself via
      -- `automatic_enable` (default true); the `servers` table below only feeds
      -- `ensure_installed`. Per-server settings would need `vim.lsp.config()`.
      require('mason-lspconfig').setup {
        ensure_installed = {}, -- explicitly set to an empty table (Kickstart populates installs via mason-tool-installer)
      }
    end,
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>cf',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        local disable_filetypes = { c = true, cpp = true, toml = true, json = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then
          return nil
        else
          return {
            timeout_ms = 500,
            lsp_format = 'fallback',
          }
        end
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'ruff_organize_imports', 'ruff_fix', 'ruff_format' },
        typescript = { 'biome', 'prettierd', 'prettier', stop_after_first = true },
      },
    },
  },

  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      -- Snippet Engine
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          {
            'rafamadriz/friendly-snippets',
            config = function()
              require('luasnip.loaders.from_vscode').lazy_load()
            end,
          },
        },
        opts = {},
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        preset = 'super-tab',
      },
      appearance = {
        nerd_font_variant = 'normal',
      },
      completion = {
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
          path = {
            opts = {
              get_cwd = function(_)
                return vim.fn.getcwd()
              end,
            },
          },
        },
      },
      snippets = { preset = 'luasnip' },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
      signature = { enabled = true },
    },
  },

  { -- You can easily change to a different colorscheme.
    -- Change the name of the colorscheme plugin below, and then
    -- change the command in the config to whatever the name of that colorscheme is.
    --
    -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
    'folke/tokyonight.nvim',
    priority = 1000, -- Make sure to load this before all the other start plugins.
    config = function()
      ---@diagnostic disable-next-line: missing-fields
      require('tokyonight').setup {
        styles = {
          comments = { italic = true }, -- Enable italics in comments
        },
        -- Replace the blue-tinted surfaces with warm macOS greys, matching
        -- the overrides in ghostty/config.
        on_colors = function(c)
          c.bg = '#292827'
          -- Tints (inlay hints, diagnostics, diffs) are blended against the stock
          -- background before on_colors runs, so redo them against this one.
          local util = require 'tokyonight.util'
          util.bg = c.bg
          c.diff.add = util.blend_bg(c.green2, 0.25)
          c.diff.delete = util.blend_bg(c.red1, 0.25)
          c.diff.change = util.blend_bg(c.blue7, 0.15)
          c.bg_dark = '#21201f'
          c.bg_dark1 = '#1b1a19'
          c.bg_float = c.bg_dark
          c.bg_popup = c.bg_dark
          c.bg_sidebar = c.bg_dark
          c.bg_statusline = c.bg_dark
          c.bg_highlight = '#353433'
          c.fg_gutter = '#4f4e4d'
          c.terminal_black = '#5f5d5b'
          c.black = c.bg_dark
          c.border = c.bg_dark
          c.terminal.black = c.bg_dark
          c.terminal.black_bright = c.terminal_black

          -- Same for text: main, secondary, comments, then dimmer hints.
          c.fg = '#dddddd'
          c.fg_float = c.fg
          c.fg_dark = '#a6a6a6'
          c.fg_sidebar = c.fg_dark
          c.comment = '#8a8886'
          c.dark5 = c.comment
          c.dark3 = '#6b6967'
          c.git.ignore = c.dark3
          c.terminal.white = c.fg_dark
          c.terminal.white_bright = c.fg
        end,
        on_highlights = function(hl, c)
          -- tokyonight paints fzf-lua with bg_float, which is bg_dark while
          -- styles.floats = "dark" (its default), so the picker reads as a
          -- separate colourscheme. Pin it to the normal background instead.
          hl.FzfLuaNormal = { fg = c.fg, bg = c.bg }
          hl.FzfLuaBorder = { fg = c.border_highlight, bg = c.bg }
          hl.FzfLuaTitle = { fg = c.orange, bg = c.bg }
          hl.FzfLuaPreviewNormal = { fg = c.fg, bg = c.bg }
        end,
      }

      -- Load the colorscheme here.
      -- Like many other themes, this one has different styles, and you could load
      -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
      vim.cmd.colorscheme 'tokyonight-moon'
    end,
  },

  -- Highlight todo, notes, etc in comments
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },

  { -- Collection of various small independent plugins/modules
    'nvim-mini/mini.nvim',
    event = 'VeryLazy',
    config = function()
      -- Better Around/Inside textobjects
      require('mini.ai').setup { n_lines = 500 }
      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      require('mini.surround').setup()
      -- Delete buffer without messing up window layout
      require('mini.bufremove').setup()
      -- Automatically insert matching brackets, quotes, etc.
      require('mini.pairs').setup()
      -- Multi-line, repeatable t/T. f/F are left to the search maps above.
      require('mini.jump').setup {
        mappings = { forward = '', backward = '' },
      }
      vim.keymap.set('n', '<leader>d', MiniBufremove.delete, { desc = '[d]elete buffer' })

      -- Simple and easy statusline.
      --  You could remove this setup call if you don't like it,
      --  and try some other statusline plugin
      local statusline = require 'mini.statusline'
      -- set use_icons to true if you have a Nerd Font
      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- ... and there is more!
      --  Check out: https://github.com/nvim-mini/mini.nvim
    end,
  },
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
    -- The `main` branch has no module system: parsers are installed via
    -- `install()` and highlighting is started per buffer by Neovim itself.
    config = function()
      require('nvim-treesitter').install {
        'bash',
        'c',
        'cpp',
        'css',
        'csv',
        'diff',
        'dockerfile',
        'gitcommit',
        'go',
        'hcl',
        'html',
        'ini',
        'java',
        'javascript',
        'jsdoc',
        'json',
        'kotlin',
        'lua',
        'luadoc',
        'luap',
        'make',
        'markdown',
        'markdown_inline',
        'python',
        'query',
        'regex',
        'rust',
        'sql',
        'terraform',
        'toml',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'xml',
        'yaml',
        'zsh',
      }

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-highlight', { clear = true }),
        callback = function(event)
          pcall(vim.treesitter.start, event.buf)
        end,
      })
    end,
  },

  require 'kickstart.plugins.debug',
  require 'kickstart.plugins.indent_line',
  require 'kickstart.plugins.lint',
  require 'kickstart.plugins.gitsigns', -- adds gitsigns recommend keymaps

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  { import = 'custom.plugins' },
  --
  -- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
  -- Or use telescope!
  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, {
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
