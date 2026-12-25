-- Database and tabular-file grids.
--
-- Requires on PATH: `duckdb` (parquet/json/xlsx/remote) and `sqlite3`
-- (sqlite/gpkg). Note that csv/tsv are deliberately NOT handled here --
-- csvview.nvim owns those, see filetype.lua.
return {
  {
    'joryeugene/dadbod-grip.nvim',
    version = '*',
    cmd = {
      'Grip',
      'GripAttach',
      'GripConnect',
      'GripQuery',
      'GripSchema',
      'GripTables',
      'GripToggle',
    },
    opts = {},
    init = function()
      local group = vim.api.nvim_create_augroup('grip-open-datafile', { clear = true })

      -- Both handlers run on BufReadCmd, which suppresses Neovim's own read of
      -- the file: these are binary formats, so loading them into a buffer only
      -- ever produces garbage. We open a grid instead and retire the placeholder.
      --
      -- `open` receives the window the file was opened into. Passing that on to
      -- grip as `reuse_win` is what keeps the grid in the pane you were in:
      -- without it grip falls back to `botright split` (view.lua:1309) and the
      -- grid lands somewhere unrelated -- which, opened from fzf-lua's ivy
      -- float, means the float's own slot.
      local function takeover(args, open)
        local path = vim.fn.fnamemodify(args.file, ':p')
        if vim.fn.filereadable(path) == 0 then
          return
        end
        local placeholder = args.buf
        vim.bo[placeholder].buftype = 'nofile'
        vim.bo[placeholder].modifiable = false

        vim.schedule(function()
          -- Resolve the window late: fzf-lua closes its float and re-targets the
          -- previous window between BufReadCmd and here.
          local target
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == placeholder then
              target = win
              break
            end
          end

          local ok, err = pcall(open, path, target)
          if not ok then
            vim.notify('grip: ' .. tostring(err), vim.log.levels.ERROR)
            return
          end

          -- Never nvim_buf_delete a buffer that is still on screen: for a
          -- `nofile` buffer with no alternate, Neovim closes the window rather
          -- than picking another buffer, which is how the pane disappeared.
          -- Retire any leftover window explicitly instead.
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == placeholder then
              if #vim.api.nvim_list_wins() > 1 then
                pcall(vim.api.nvim_win_close, win, true)
              else
                vim.api.nvim_win_set_buf(win, vim.api.nvim_create_buf(true, false))
              end
            end
          end
          if vim.api.nvim_buf_is_valid(placeholder) then
            pcall(vim.api.nvim_buf_delete, placeholder, { force = true })
          end
        end)
      end

      -- Parquet (and friends) go through DuckDB. A bare file path makes grip
      -- force the connection to the active duckdb: session, or duckdb::memory:
      -- if there is none.
      vim.api.nvim_create_autocmd('BufReadCmd', {
        group = group,
        pattern = { '*.parquet', '*.arrow', '*.orc', '*.ndjson', '*.jsonl' },
        desc = 'Open columnar data files as a grip grid',
        callback = function(args)
          takeover(args, function(path, win)
            require('dadbod-grip').open(path, nil, { write = true, reuse_win = win })
          end)
        end,
      })

      -- Plain SQLite: connect with the native sqlite3 adapter and browse tables.
      -- Deliberately not DuckDB's sqlite_scanner (:GripAttach), which type-checks
      -- declared column types against actual values and dies on anything stored
      -- off-declaration -- see the gpkg note below.
      local function open_sqlite(path)
        vim.cmd('GripConnect sqlite:' .. path)
        vim.cmd 'GripTables'
      end

      vim.api.nvim_create_autocmd('BufReadCmd', {
        group = group,
        pattern = { '*.sqlite', '*.sqlite3', '*.db' },
        desc = 'Open SQLite files as a grip grid',
        callback = function(args)
          takeover(args, open_sqlite)
        end,
      })

      -- GeoPackage: read via DuckDB's spatial extension so geometry renders as
      -- WKT. ST_Read goes through GDAL, which understands the GeoPackage binary
      -- header ("GP" magic + envelope wrapping the WKB); the raw sqlite blob
      -- route cannot, and DuckDB's sqlite_scanner refuses the column outright
      -- ("declared as text, found GP of type blob").
      --
      -- Requires `LOAD spatial;` in ~/.duckdbrc: grip never emits LOAD, and
      -- spatial is not an autoloadable extension.
      --
      -- Read-only, unavoidably: ST_Read is a GDAL table function, not a table
      -- with primary keys, so grip's write mode does not apply. For attribute
      -- edits, open the same file as SQLite -- :GripConnect sqlite:<path>.
      local last_gpkg

      local function open_geo(path, win)
        -- Ask the gpkg which table holds geometry and what the column is called;
        -- assuming "geom" breaks on layers that use another name.
        local meta = vim.fn.systemlist {
          'sqlite3',
          '-separator',
          '\t',
          path,
          'SELECT table_name, column_name FROM gpkg_geometry_columns LIMIT 1',
        }
        local layer, geom
        if vim.v.shell_error == 0 and meta[1] then
          layer, geom = meta[1]:match '^(.-)\t(.*)$'
        end
        -- Tile-pyramid or attribute-only GeoPackages have no geometry layer;
        -- there is nothing for ST_Read to do, so fall back to SQLite.
        if not layer or layer == '' then
          vim.notify('gpkg: no geometry layer, opening as SQLite', vim.log.levels.INFO)
          open_sqlite(path)
          return
        end

        local sql = string.format(
          "SELECT * REPLACE (ST_AsText(%s) AS %s) FROM ST_Read('%s', layer = '%s')",
          geom,
          geom,
          path:gsub("'", "''"),
          layer:gsub("'", "''")
        )
        require('dadbod-grip').open(sql, 'duckdb::memory:', { reuse_win = win })
      end

      vim.api.nvim_create_autocmd('BufReadCmd', {
        group = group,
        pattern = '*.gpkg',
        desc = 'Open GeoPackage files as a grip grid with WKT geometry',
        callback = function(args)
          takeover(args, function(path, win)
            last_gpkg = path
            open_geo(path, win)
          end)
        end,
      })

      vim.api.nvim_create_user_command('GripGeo', function(cmd_opts)
        local path = cmd_opts.args ~= '' and vim.fn.expand(cmd_opts.args) or last_gpkg
        if not path or vim.fn.filereadable(path) == 0 then
          vim.notify('GripGeo: no readable GeoPackage (pass a path)', vim.log.levels.WARN)
          return
        end
        last_gpkg = path
        open_geo(path)
      end, {
        nargs = '?',
        complete = 'file',
        desc = 'GeoPackage layer with geometry as WKT (read-only)',
      })
    end,
  },
}
