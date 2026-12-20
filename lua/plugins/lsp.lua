-- calls the second init in this config
local lsp_manager = require('lsp')
-- Before any server, formatter or linter below can start.
lsp_manager.add_mason_to_path()
lsp_manager.setup()

lsp_manager.lsp_config()

vim.g.markdown_fenced_languages = {
  'sh', 'bash=sh', 'python', 'py=python', 'javascript', 'js=javascript',
  'typescript', 'ts=typescript', 'html', 'css', 'json', 'lua', 'vim',
}

-- [Dependencies] Mason auto install once you open the Mason panel
return {
  {
    'https://github.com/mason-org/mason.nvim',
    cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonLog', 'MasonUpdate' },
    keys = {
      { 'n', '<leader>pm', function()
        vim.cmd('Mason')
        local registry = require('mason-registry')
        registry.refresh(function()
          local tools = lsp_manager.get_mason_tools()
          for i = 1, #tools do
            local pkg_name = tools[i]
            local ok, pkg = pcall(registry.get_package, pkg_name)
            if ok and not pkg:is_installed() then
              vim.schedule(function()
                pkg:install()
                vim.notify('Auto installing ' .. pkg_name, vim.log.levels.INFO,
                  { title = 'Stellar:Install' })
              end)
            end
          end
        end)
      end, { desc = '[Panel] Mason' } }
    },
    setup = function()
      require('mason').setup({
        ui = { icons = { package_installed = '✓', package_pending = '➜', package_uninstalled = '✗' } },
      })
    end,
  },

  {
    'https://github.com/neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
  },

  {
    'https://github.com/stevearc/conform.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    keys = {
      { 'n', '<leader>cf', function()
        require('conform').format({ async = true, lsp_format = 'fallback' })
      end, { desc = 'Format file' } }
    },
    setup = function()
      local conform = require('conform')
      conform.setup({
        -- Generate conform config from unified registry (lazy - call at setup time)
        formatters_by_ft = lsp_manager.get_conform_config(),
        format_on_save = function(bufnr)
          local ft = vim.bo[bufnr].filetype
          local multi = { javascript = true, javascriptreact = true, typescript = true, typescriptreact = true, html = true, css = true }
          return {
            timeout_ms = 800,
            lsp_format = 'fallback',
            stop_after_first = multi[ft] or false,
          }
        end,
      })
    end
  },

  {
    'https://github.com/mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    setup = function()
      local lint = require('lint')

      -- Use centralized linter config from registry
      lint.linters_by_ft = lsp_manager.get_lint_config()

      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
        group = vim.api.nvim_create_augroup('DIY_Linting', { clear = true }),
        callback = function()
          vim.schedule(function()
            lint.try_lint()
          end)
        end,
      })
    end
  },

  {
    'https://github.com/DrKJeff16/lazydev.nvim',
    version = 'fix/uri-deprecations',
    ft = 'lua',
    setup = function()
      -- finds types.yazi
      local utils = require('libs.utils')

      -- Yazi
      local homedir = vim.uv.os_homedir()
      local yazi_path = utils.is_windows()
        and vim.fs.joinpath(homedir, 'AppData', 'Roaming', 'yazi', 'plugins', 'types.yazi')
        or vim.fs.joinpath(homedir, '.config', 'yazi', 'plugins', 'types.yazi')

      -- Hypr
      local hyprland_stubs = '/usr/share/hypr/stubs'

      require('lazydev').setup({
        library = {
          'nvim-lspconfig',
          'snacks.nvim',
          'resonance.nvim',
          'jisho.nvim',
          'blink.cmp',
          'heirline.nvim',
          'conform.nvim',
          'nvim-dap',
          'nvim-treesitter',
          'nvim-treesitter.config',
          vim.fn.stdpath('config') .. '/lua',
          {
            path = yazi_path,
            words = { 'ya', 'cx' }
          },
          {
            path = hyprland_stubs,
            words = { 'hl', }
          }
        },
      })
    end
  },

  {
    'https://github.com/Saghen/blink.cmp',
    version = vim.version.range('1'),
    dependencies = {
      'https://github.com/rafamadriz/friendly-snippets',
    },
    event = { 'InsertEnter', 'CmdlineEnter' },
    setup = function()
      require('blink.cmp').setup({

        enabled = function()
          local bo = vim.bo
          if bo.buftype == 'prompt' or bo.filetype == 'snacks_picker_input' then
            return false
          end

          -- 2. only detect if you're in the "comment state" during insert mode
          local mode = vim.fn.mode
          if mode():sub(1, 1) == 'i' then
            local cursor = vim.api.nvim_win_get_cursor(0)
            local row, col = cursor[1], cursor[2]

            local ok, node = pcall(vim.treesitter.get_node, {
              bufnr = 0,
              pos = { row - 1, math.max(0, col - 1) },
            })
            if ok and node and node.type and node:type():find('comment') then
              return false
            end
          end

          return true
        end,

        keymap = { preset = 'enter' },
        appearance = { nerd_font_variant = 'mono' },

        signature = {
          window = {
            border = { 'rounded' },
          },
        },

        completion = {
          ghost_text = {
            enabled = true,
          },
          documentation = {
            auto_show = true,
            window = {
              border = {
                { '', 'DiagnosticInfo' },
                '─', '╮', '│', '╯', '─', '╰', '│',
              },
              winhighlight =
              'Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpDocCursorLine,Search:None',
            }
          },
          menu = {
            winhighlight =
            'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,CursorLine:BlinkCmpDocCursorLine,Search:None',
            scrollbar = true,
            auto_show_delay_ms = 200,
            border = {
              { '󱐋', 'DiagnosticWarn' },
              '─', '╮', '│', '╯', '─', '╰', '│',
            },
            draw = {
              align_to = 'cursor',
              columns = { { 'kind_icon' }, { 'label', gap = 1 }, { 'menu', gap = 1 } },
              components = {
                label = {
                  text = function(ctx)
                    return require('colorful-menu').blink_components_text(ctx)
                  end,
                  highlight = function(ctx)
                    return require('colorful-menu').blink_components_highlight(ctx)
                  end,
                },
                menu = {
                  text = function(ctx)
                    local menu_labels = {
                      lsp = '[LSP]',
                      buffer = '[Buffer]',
                      snippets = '[LuaSnip]',
                      path = '[Path]',
                      lazydev = '[LazyDev]',
                      telegram = '[Telegram]',
                    }
                    return menu_labels[ctx.source_name] or ('[' .. ctx.source_name .. ']')
                  end,
                  highlight = 'Comment',
                },
              },
            },
          },
        },

        cmdline = {
          enabled = true,
          keymap = {
            preset = 'enter',
            ['<C-y>'] = { 'select_and_accept' },
          },
          completion = {
            list = { selection = { preselect = false } },
            menu = {
              auto_show = true,
            },
            ghost_text = {
              enabled = true,
            },
          },
        },

        sources = {
          default = function()
            if vim.bo.filetype == 'lua' then
              return { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' }
            end
            if vim.bo.filetype == 'telegram' then
              return { 'telegram', 'lsp', 'snippets', 'path' }
            end
            return { 'lsp', 'path', 'snippets', 'buffer' }
          end,
          providers = {
            lazydev = {
              name = 'LazyDev',
              module = 'lazydev.integrations.blink',
              score_offset = 100,
            },
            snippets = {
              opts = {
                friendly_snippets = true,
              }
            },
            telegram = {
              module = 'telegram.blink'
            },
          },
        },

        fuzzy = { implementation = 'prefer_rust_with_warning' },
      })
    end
  },

  -- [Diagnostic] Load after LSP attaches
  -- https://github.com/rachartier/tiny-inline-diagnostic.nvim/issues/112#issuecomment-2784644922
  {
    'https://github.com/rachartier/tiny-inline-diagnostic.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    setup = function()
      require('tiny-inline-diagnostic').setup({
        preset = 'modern',
        signs = { diag = '  ' },
        transparent_cursorline = true,
        options = {
          virt_texts = {
            priority = 2048,
          },
          show_source = {
            enabled = true,
          },
        },
      })
    end
  }
}
