---@module 'snacks'

local power = require('libs.power')

local function setup()
  local Snacks = require('snacks')

  Snacks.setup({
    bigfile = {
      enabled = true,
      notify = true,
      size = 1.5 * 1024 * 1024, -- 1.5MB
      line_length = 1500,
    },
    explorer = { enabled = true },
    image = { enabled = power.is_ac() },
    indent = {
      enabled = true,
      indent = {
        hl = 'SnacksIndentInactive',
      },
      scope = {
        enabled = true,
        underline = false,
        hl = {
          'SnacksIndent1',
          'SnacksIndent2',
          'SnacksIndent3',
          'SnacksIndent4',
          'SnacksIndent5',
          'SnacksIndent6',
          'SnacksIndent7',
        },
      },
    },
    input = { enabled = false },
    profiler = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
    words = { enabled = true },
    styles = {},
    scroll = {
      enabled = power.is_ac(),
      animate = { duration = { step = 10, total = 50 }, easing = 'linear' },
    },
    statuscolumn = {
      enabled = true,
      folds = { open = true, git_hl = true },
    },
    notifier = {
      enabled = true,
      timeout = 3000,
      width = { min = 40, max = 0.4 },
      height = { min = 1, max = 0.1 },
      margin = { top = 1, right = 1, bottom = 1 },
      padding = true,
      sort = { 'level', 'added' },
      style = 'compact',
      top_down = true,
      date_format = '%R',
      refresh = 150,
    },

    dashboard = require('plugins.core.snacks.dashboard'),
    picker = require('plugins.core.snacks.picker'),
  })

  local key = require('plugins.core.snacks.keys')
  local keymap_set = Snacks.keymap.set

  local set_keys = function(keys)
    for i = 1, #keys do
      local k = keys[i]
      local lhs, rhs = k[1], k[2]

      if lhs and rhs then
        local opts = {}
        if k.desc then opts.desc = k.desc end
        if k.nowait ~= nil then opts.nowait = k.nowait end
        if k.silent ~= nil then opts.silent = k.silent end
        if k.expr ~= nil then opts.expr = k.expr end
        if k.buf ~= nil then opts.buf = k.buf end

        local mode = k.mode or 'n'
        if type(mode) == 'table' then
          for j = 1, #mode do
            keymap_set(mode[j], lhs, rhs, opts)
          end
        else
          keymap_set(mode, lhs, rhs, opts)
        end
      end
    end
  end

  set_keys(key)

  _G.dd = function(...) Snacks.debug.inspect(...) end

  -- NOTE: can enable this if you want snacks notifier shows lsp progress
  -- require('plugins.core.snacks.lsp_progress')

  if require('libs.utils').is_compatible_version('0.11') then
    ---@diagnostic disable-next-line: duplicate-set-field
    vim._print = function(_, ...) dd(...) end
  else
    vim.print = _G.dd
  end

  local Toggle = Snacks.toggle
  Toggle.option('spell', { name = 'Spelling' }):map('<leader>us')
  Toggle.option('wrap', { name = 'Wrap' }):map('<leader>uw')
  Toggle.option('relativenumber', { name = 'Relative Number' }):map('<leader>uL')
  Toggle.diagnostics():map('<leader>ud')
  Toggle.line_number():map('<leader>ul')
  Toggle.option('conceallevel',
    { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 }):map('<leader>uc')
  Toggle.treesitter():map('<leader>uT')
  Toggle.option('background', { off = 'light', on = 'dark', name = 'Dark Background' }):map(
    '<leader>uB')
  Toggle.inlay_hints():map('<leader>uh')
  Toggle.new({
    id = 'codelens',
    name = 'CodeLens',
    get = function() return vim.lsp.codelens.is_enabled({ bufnr = 0 }) end,
    set = function(state) vim.lsp.codelens.enable(state, { bufnr = 0 }) end,
  }):map('<leader>cc')
  Toggle.indent():map('<leader>ug')
  Toggle.dim():map('<leader>uD')
end

return {
  'https://github.com/folke/snacks.nvim',
  priority = 900,
  lazy = false,
  config = setup,
}
