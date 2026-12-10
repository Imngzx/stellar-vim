-- [Key note] Load on VeryLazy
-- One-shot public-API setup shared between flash-any's Resonance build hook
-- (runs only on install/update) and config (runs on VeryLazy).
local flash_any_initialized = false
local function setup_flash_any()
  if flash_any_initialized then return end
  require('flash-any').setup({
    char = true,
    sources = {
      { name = 'pinyin', fuzzy = true },
      { name = 'japanese', matcher = 'initial' },
      'latin',
      {
        matcher = 'prefix',
        fallback = true,
        data = {
          ['，'] = ',',
          ['。'] = '.',
          ['、'] = '\\',
          ['；'] = ';',
          ['：'] = ':',
          ['！'] = '!',
          ['？'] = '?',
          ['（'] = '(',
          ['）'] = ')',
          ['【'] = '[',
          ['】'] = ']',
          ['「'] = '[',
          ['」'] = ']',
          ['『'] = '{',
          ['』'] = '}',
          ['《'] = '<',
          ['》'] = '>',
          ['“'] = '"',
          ['”'] = '"',
          ['‘'] = "'",
          ['’'] = "'",
          ['——'] = '--',
          ['……'] = '...',
          ['～'] = '~',
          ['·'] = '`',
          ['→'] = '->',
          ['←'] = '<-',
          ['⇒'] = '=>',
        },
      },
    },
  })
  -- Set after setup() succeeds so a failed build-time attempt can retry on VeryLazy.
  flash_any_initialized = true
end

return {
  {
    'https://github.com/Imngzx/futa-ri.nvim',
    event = 'InsertEnter',
  },
  {
    'https://github.com/dirichy/imselect.nvim',
    event = 'InsertEnter',
    config = function()
      require('imselect').setup()
    end
  },
  {
    'https://github.com/folke/which-key.nvim',
    lazy = true,
    config = function()
      local wk = require('which-key')

      wk.setup({
        preset = 'modern', -- 可选: classic, modern, helix
        delay = function(ctx)
          return ctx.plugin and 0 or 250 -- 稍微延迟，避免快速盲打时屏幕闪烁
        end,
        -- which-key's ModeChanged blocks in getcharstr() before heirline's ModeChanged runs,
        -- so flush the statusline here for instant visual/op-pending mode updates.
        defer = function(ctx)
          pcall(vim.api.nvim__redraw, { statusline = true, flush = true })
          return ctx.mode == 'V' or ctx.mode == '<C-V>'
        end,
        win = {
          border = 'rounded', -- 与你全局的圆角风格统一
          padding = { 1, 2 }, -- 上下 1 行，左右 2 列的内边距，呼吸感更好
        },
      })

      -- 2. 🏷️ 注册你所有的快捷键前缀和精美图标
      wk.add({
        { '<leader>a', group = 'AI', icon = ' ' },
        { '<leader>b', group = 'Buffer', icon = '󰓩 ' },
        { '<leader>c', group = 'Code', icon = ' ' },
        { '<leader>d', group = 'Debug', icon = ' ' },
        { '<leader>e', group = 'Explorer', icon = '󰙅 ' },
        { '<leader>f', group = 'Find/File', icon = '󰈞 ' },
        { '<leader>g', group = 'Git', icon = '󰊢 ' },
        { '<leader>gp', group = 'Neogit Panel', icon = '󰊢 ' },
        { '<leader>H', group = 'Open Dahsboard (Home)', icon = ' ' },
        { '<leader>j', group = 'Multicursor', icon = '󰪥 ' },
        { '<leader>n', group = 'Minimap', icon = '🗺️ ' },
        { '<leader>p', group = 'Panel/Project', icon = '󰏖 ' },
        { '<leader>q', group = 'Quit', icon = '󰗼 ' },
        { '<leader>r', group = 'Run', icon = ' ' },
        { '<leader>s', group = 'Search', icon = ' ' },
        { '<leader>t', group = 'Translate', icon = ' ' },
        { '<leader>T', group = 'Telegram', icon = ' ' },
        { '<leader>u', group = 'UI/Toggles', icon = '󰙵 ' },
        { '<leader>w', group = 'Write/Quit', icon = ' / 󰩈 ' },
        { '<leader>z', group = 'Zettelkasten', icon = ' ' },

        { '<leader>/', group = 'Grep', icon = '󱎸 ' },

        { '[', group = 'Prev', icon = '󰒮 ' },
        { ']', group = 'Next', icon = '󰒭 ' },
        { 'g', group = 'Goto', icon = '󰜎 ' },
        { 's', group = 'Surround', icon = '󰑄 ' },
        { 'z', group = 'Fold', icon = '󱃅 ' },

        -- NOTE: Built-in Neovim 0.13 multicursor (label-only, no keymap override)
        { 'Q', desc = 'Multicursor: toggle / each line', mode = { 'n', 'x' }, icon = '󰪥 ' },
        { 'zq', desc = 'Multicursor: at repeated motion', mode = { 'n', 'x' }, icon = '󰪥 ' },
        { 'gQ', desc = 'Multicursor: restore previous', mode = 'n', icon = '󰪥 ' },
        { 'g<C-a>', desc = 'Multicursor: insert numbers', mode = 'n', icon = '󰪥 ' },
        { ']C', desc = 'Multicursor: next cursor', mode = 'n', icon = '󰪥 ' },
        { '[C', desc = 'Multicursor: prev cursor', mode = 'n', icon = '󰪥 ' },

        -- bpm tab
        { '<leader><tab>', group = 'Workspace/Tabs', icon = '󰓩 ' },
      })

      vim.keymap.set('n', '<leader>?',
        function() wk.show({ global = false }) end,
        { desc = 'Buffer local keymaps' }
      )
    end
  },

  {
    'https://github.com/nvim-mini/mini.diff',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      local mini_diff = require('mini.diff')

      mini_diff.setup({
        view = {
          style = 'sign',
          signs = { add = '│', change = '│', delete = '│' },
        },
        mappings = {
          -- Apply hunks inside a visual/operator region
          apply = '<leader>gh',

          -- Reset hunks inside a visual/operator region
          reset = '<leader>gH',

          -- Hunk range textobject to be used inside operator
          -- Works also in Visual mode if mapping differs from apply and reset
          textobject = '<leader>gh',

          -- Go to hunk range in corresponding direction
          goto_first = '[H',
          goto_prev = '[h',
          goto_next = ']h',
          goto_last = ']H',
        },
      })
      vim.keymap.set('n', '<leader>go', function()
        mini_diff.toggle_overlay(0)
      end, { desc = 'Toggle diff' })
    end
  },

  {
    'https://github.com/Imngzx/ascetic.nvim',
    cond = false,
    event = { 'BufReadPost', 'BufNewFile' },
    keys = {
      { 'n', '<leader>ua', '<cmd>AsceticToggle<cr>', { desc = 'Toggle Ascetic' } },
    },
    config = function()
      local Ascetic = require('ascetic')

      Ascetic.setup({
        enabled = true,
        smart_j_k = true,
        threshold = 10,
        timeout = 2000,
        message = function(key)
          local insults = {
            j = 'Down down down... use `C-d` bro!',
            k = 'Up up up... use `C-u` instead!',
          }
          return insults[key] or ('Stop pressing `%s`!'):format(key)
        end,
      })
    end
  },

  {
    'https://github.com/NeogitOrg/neogit',
    dependencies = 'https://github.com/nvim-lua/plenary.nvim',

    cmd = 'Neogit',
    keys = {
      { 'n', '<leader>gpt', function() require('neogit').open({ kind = 'replace' }) end, { desc = 'Neogit (Tab)' } },
      { 'n', '<leader>gps', function() require('neogit').open({ kind = 'split_below_all' }) end, { desc = 'Neogit (Split Below)' } },
      { 'n', '<leader>gpf', function() require('neogit').open({ kind = 'floating' }) end, { desc = 'Neogit (Float)' } },
      { 'n', '<leader>gpv', function() require('neogit').open({ kind = 'vsplit' }) end, { desc = 'Neogit (VSplit)' } },
    },

    setup = function()
      require('neogit').setup({
        disable_context_highlighting = true,
        disable_insert_on_commit = 'auto',

        filewatcher = {
          interval = 1000,
          enabled = true,
        },

        graph_style = 'unicode',
        process_spinner = false,
        kind = 'replace',

        floating = {
          relative = 'editor',
          width = 0.8,
          height = 0.8,
          style = 'minimal',
          border = 'rounded',
        },

        disable_line_numbers = true,
        disable_relative_line_numbers = true,
        console_timeout = 2000,
        auto_show_console = true,
        auto_close_console = true,
        notification_icon = '󰊢 ',

        status = {
          show_head_commit_hash = true,
          recent_commit_count = 10,
          HEAD_padding = 10,
          HEAD_folded = false,
          mode_padding = 3,
          mode_text = {
            M = 'modified',
            N = 'new file',
            A = 'added',
            D = 'deleted',
            C = 'copied',
            U = 'updated',
            R = 'renamed',
            T = 'changed',
            DD = 'unmerged',
            AU = 'unmerged',
            UD = 'unmerged',
            UA = 'unmerged',
            DU = 'unmerged',
            AA = 'unmerged',
            UU = 'unmerged',
            ['?'] = '',
          },
        },

        commit_editor = {
          kind = 'floating',
          show_staged_diff = true,
          staged_diff_split_kind = 'split',
          spell_check = false,
        },

        commit_select_view = { kind = 'tab' },
        commit_view = { kind = 'vsplit', verify_commit = vim.fn.executable('gpg') == 1 },
        log_view = { kind = 'tab' },
        rebase_editor = { kind = 'auto' },
        reflog_view = { kind = 'tab' },
        merge_editor = { kind = 'auto' },
        preview_buffer = { kind = 'floating_console' },
        popup = { kind = 'split', show_title = false },
        stash = { kind = 'tab' },
        refs_view = { kind = 'tab' },

        signs = {
          hunk = { '', '' },
          item = { '', '' },
          section = { '', '' },
        },

        integrations = {
          telescope = false,
          fzf_lua = false,
          mini_pick = false,
          snacks = true,
        },

        sections = {
          sequencer = { folded = false, hidden = false },
          untracked = { folded = false, hidden = false },
          unstaged = { folded = false, hidden = false },
          staged = { folded = false, hidden = false },
          stashes = { folded = true, hidden = false },
          recent = { folded = true, hidden = false },
          rebase = { folded = true, hidden = false },
        },

        mappings = {
          commit_editor = {
            ['q'] = 'Close', ['C'] = 'Submit', ['X'] = 'Abort',
          },
          status = {
            ['q'] = 'Close', ['s'] = 'Stage', ['u'] = 'Unstage',
          },
          popup = {
            ['c'] = 'CommitPopup', ['P'] = 'PushPopup', ['p'] = 'PullPopup',
          },
        },
      })

      -- With kind = 'replace', closing Neogit puts the old buffer back in the
      -- same window but leaves Neogit's highlight namespace on it. That breaks
      -- highlight resolution (heirline tabline icons lose their colour).
      local api = vim.api
      api.nvim_create_autocmd('BufWinEnter', {
        group = api.nvim_create_augroup('custom.neogit_hl_ns', { clear = true }),
        desc = 'Neogit: drop its leftover window highlight namespace',
        callback = function(args)
          if vim.bo[args.buf].filetype:find('^Neogit') then return end
          local win = api.nvim_get_current_win()
          local ns = api.nvim_get_hl_ns({ winid = win })
          if ns <= 0 then return end
          for name, id in pairs(api.nvim_get_namespaces()) do
            if id == ns then
              if name:find('^neogit%-') then api.nvim_win_set_hl_ns(win, 0) end
              return
            end
          end
        end,
      })
    end
  },

  {
    'https://github.com/dirichy/flash-any.nvim',
    dependencies = {
      'https://github.com/folke/flash.nvim',
      'https://github.com/dirichy/flash-any-pinyin.nvim',
      'https://github.com/dirichy/flash-any-japanese.nvim',
      -- 'https://github.com/dirichy/flash-any-nerdfont.nvim',
    },
    version = 'main',
    -- Resonance `lazy = true` keeps `keys`/`cmd` triggers and adds `VeryLazy`
    -- as a fallback so `char = true` wraps f/F/t/T right after UIEnter without
    -- hurting startup time.
    lazy = true,
    build = function()
      local pkgs = { 'flash.nvim', 'flash-any.nvim', 'flash-any-pinyin.nvim',
        'flash-any-japanese.nvim' }
      for i = 1, #pkgs do
        pcall(vim.cmd.packadd, pkgs[i])
      end
      setup_flash_any()
    end,
    cmd = 'FlashAnyBuildTable',
    keys = {
      { { 'n', 'x', 'o' }, '<CR>', function() require('flash-any').jump() end, { desc = 'Flash-any' } },
      { { 'n', 'x', 'o' }, '<S-CR>', function() require('flash').treesitter() end, { desc = 'Flash treesitter' } },
      { 'o', 'r', function() require('flash-any').remote() end, { desc = 'Remote flash' } },
      { { 'o', 'x' }, 'R', function() require('flash').treesitter_search() end, { desc = 'Treesitter search' } },
      { { 'c' }, '<c-s>', function() require('flash').toggle() end, { desc = 'Toggle flash search' } },
      { { 'n', 'x', 'o' }, '<leader>sf', function() require('flash-any').search() end, { desc = 'Flash-any search (forward)' } },
      { { 'n', 'x', 'o' }, '<leader>sF', function() require('flash-any').search({ search = { forward = false } }) end, { desc = 'Flash-any search (backward)' } },
    },
    config = setup_flash_any,
  },
}
