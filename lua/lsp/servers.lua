---@module 'lsp.servers'
--- Unified LSP server + formatter registry
--- Single source of truth for: LSP configs, formatters, Mason packages

local fn = vim.fn
local have_exe = fn.executable

local M = {}

--[[
Server spec format:
  - Simple (string/boolean): name = mason_package_name or true (same name)
    jsonls = 'json-lsp',        -- Mason package 'json-lsp', server name 'jsonls'
    -- Note: simple specs don't support formatters

  - Complex (table): name = { config_module, mason?, mason_name?, config_key?, formatter? }
    clangd = { 'c-language', mason = false, formatter = { name = 'clang_format', mason = 'clang-format', ft = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' } } }
    ruff = { 'python', mason = true, config_key = 'ruff', formatter = { name = 'ruff_format', mason = false, ft = { 'python' } } }
    ['lua-language-server'] = { 'lua', mason = true, config_key = 'lua_ls' }  -- uses lua-ls built-in formatter
    taplo = { false, mason = true, formatter = { name = 'taplo', mason = false, ft = { 'toml' } } }  -- no config module, has formatter
    bashls = { false, mason = true, mason_name = 'bash-language-server', formatter = { name = 'shfmt', mason = 'shfmt', ft = { 'sh', 'bash' } } }

  - Formatter-only (no LSP server): name = { formatter_only = true, ft = {...}, mason = ..., name = ... }
    prettier = { formatter_only = true, ft = { 'javascript', 'html', 'css' }, mason = 'prettier', name = 'prettier' }
    shfmt = { formatter_only = true, ft = { 'sh', 'bash' }, mason = 'shfmt', name = 'shfmt' }

formatter sub-spec:
  - name: conform.nvim formatter name (required)
  - mason: false (bundled with LSP), true (same name), string (Mason package name)
  - ft: filetypes this formatter applies to (required if formatter present)

config_module:
  - string: module name under 'lsp.servers.*' (e.g., 'c-language' -> lsp.servers.c-language)
  - false: no config module (uses default nvim-lspconfig config)
--]]

M.servers = {
  -- ============ Simple servers (no custom config, no formatter) ============
  --[Meson]
  mesonlsp = 'mesonlsp',

  -- [json]
  jsonls = 'json-lsp',

  -- [for .fish files]
  fish_lsp = 'fish-lsp',

  -- [HTML]
  html = 'html-lsp',
  emmet_language_server = 'emmet-language-server',

  -- ============ Complex servers (require config modules or formatters) ============
  -- [toml]
  tombi = {
    false,
    mason = true,
    formatter = { name = 'tombi', mason = false, ft = { 'toml' } }
  },

  -- [bash, sh]
  bashls = {
    false,
    mason = true,
    mason_name = 'bash-language-server',
    formatter = { name = 'shfmt', mason = 'shfmt', ft = { 'sh', 'bash' } },
  },

  -- [c, c++]
  clangd = {
    'c-language',
    mason = have_exe('clangd') == 0,
    formatter = {
      name = 'clang_format',
      mason = false,
      ft = { 'c', 'c.doxygen', 'cpp', 'cpp.doxygen', 'objc', 'objcpp', 'cuda' }
    },
  },
  -- clice = {
  --   false,
  --   mason = false,
  --   formatter = {
  --     name = 'clang-format',
  --     mason = false,
  --     ft = { 'c', 'c.doxygen', 'cpp', 'cpp.doxygen', 'objc', 'objcpp', 'cuda' }
  --   },
  -- },
  neocmake = {
    'cmake',
    mason = true,
    mason_name = 'neocmakelsp',
    formatter = {
      name = 'cmake_format',
      mason = 'cmakelang',
      ft = { 'cmake' }
    }

  },

  -- [go]
  gopls = {
    'golang',
    mason = true,
    formatter = { name = 'gofumpt', mason = 'gofumpt', ft = { 'go' } },
  },

  -- [zig]
  zls = {
    'zig',
    mason = have_exe('zls') == 0,
    mason_name = 'zls',
    formatter = {
      name = 'zigfmt',
      mason = false,
      ft = { 'zig', 'zir' }
    },
  },

  -- [rust]
  rust_analyzer = {
    'rust',
    mason = have_exe('rust-analyzer') == 0,
    mason_name = 'rust-analyzer',
    formatter = { name = 'rustfmt', mason = false, ft = { 'rust' } },
  },

  -- [qml] (for quickshell)
  qmlls6 = { 'qml', mason = false },

  -- luau (Roblox)
  ['luau-lsp'] = { 'luau', mason = true },

  -- [lua]
  lua_ls = {
    'lua',
    mason = have_exe('lua-language-server') == 0,
    mason_name = 'lua-language-server',
    config_key = 'lua_ls',
    -- uses lua-ls built-in formatter, no external formatter
  },

  -- [python]
  -- basedpyright = { 'python', mason = true, config_key = 'basedpyright', formatter = { name = 'ruff_format', mason = false, ft = { 'python' } } },
  ruff = {
    'python',
    mason = true,
    config_key = 'ruff',
    formatter = { name = 'ruff_format', mason = false, ft = { 'python' } },
  },
  ty = { 'python', mason = true, config_key = 'ty' },

  -- [nix]
  -- Prefer nixd when installed (NixOS / pkgs.nixd); fall back to nil_ls via Mason
  nixd = have_exe('nixd') == 1 and {
    false,
    mason = false,
    formatter = {
      name = 'nixfmt',
      mason = have_exe('nixfmt') == 0 and 'nixfmt' or false,
      ft = { 'nix' },
    },
  } or nil,
  nil_ls = have_exe('nixd') == 0 and {
    false,
    mason = have_exe('nil') == 0,
    mason_name = 'nil',
    formatter = {
      name = 'nixfmt',
      mason = have_exe('nixfmt') == 0 and 'nixfmt' or false,
      ft = { 'nix' },
    },
  } or nil,

  -- [markdown]
  rumdl = {
    'markdown',
    mason = true,
    config_key = 'rumdl',
    formatter = { name = 'rumdl', mason = false, ft = { 'markdown' } },
  },
  md_oxide = {
    'markdown',
    mason = true,
    mason_name = 'markdown-oxide',
    config_key = 'markdown_oxide'
  },

  -- vue (commented)
  -- vtsls = { 'vue', mason = 'vue-language-server', config_key = 'vtsls', formatter = { name = 'prettier', mason = 'prettier', ft = { 'vue', 'typescript', 'javascript' } } },

  -- ============ Formatter-only (no LSP server) ============
  prettier = {
    formatter_only = true,
    ft = {
      'javascript',
      'javascriptreact',
      'typescript',
      'typescriptreact',
      'html',
      'css',
      'yaml',
    },
    mason = 'prettier',
    name = 'prettier',
  },
  jq = { formatter_only = true, ft = { 'json' }, mason = 'jq', name = 'jq' },
  goimports = { formatter_only = true, ft = { 'go' }, mason = 'goimports', name = 'goimports' },
}

-- Non-LSP tools installed via Mason (debuggers, linters, etc. - no formatter entry)
M.tools = {
  'codelldb', -- C/C++/Rust debugger
  'shellcheck', -- Shell linter (used by bashls)
  'gomodifytags', -- Go struct tag modifier
  'impl', -- Go interface implementation generator
  'delve', -- Go debugger
  -- 'vue-language-server', -- Vue LSP (commented)
}

-- Linters: name -> { ft = {...}, mason? }
-- Used for nvim-lint linters_by_ft and Mason auto-install
M.linters = {
  htmlhint = { ft = { 'html' }, mason = 'htmlhint' },
  golangcilint = { ft = { 'go' }, mason = 'golangci-lint' },
  statix = { ft = { 'nix' }, mason = have_exe('statix') == 0 and 'statix' or false },
  deadnix = have_exe('deadnix') == 1 and { ft = { 'nix' }, mason = false } or nil, -- not in Mason
}

return M
