local api = vim.api
local async = vim.async
local conditions = require('heirline.conditions')
local colors = require('plugins.heirline.colors')
local _lsp_args = { bufnr = 0 }
local nvim_get_current_buf = api.nvim_get_current_buf
local nvim_get_mode = api.nvim_get_mode
local nvim_command = api.nvim_command
local nvim_redraw = api.nvim__redraw
local _redraw_stl_opts = { statusline = true, flush = true }
local reg_recording = vim.fn.reg_recording
local mode_colors = colors.mode_colors

-- Schedule statusline redraw on ModeChanged (coalesced): calling nvim__redraw
-- synchronously while Neovim is transiently in Normal mode inside `norm!`
-- (e.g. Snacks picker preview's `norm! zzze`) clamps an Insert-mode cursor left by 1.
local mode_redraw_pending = false
api.nvim_create_autocmd('ModeChanged', {
  group = api.nvim_create_augroup('HeirlineMode', { clear = true }),
  callback = function()
    if mode_redraw_pending then return end
    mode_redraw_pending = true
    vim.schedule(function()
      mode_redraw_pending = false
      pcall(nvim_redraw, _redraw_stl_opts)
    end)
  end
})

-- Cached macro recording register updated on RecordingEnter/Leave
local recording_reg = reg_recording()
local recording_group = api.nvim_create_augroup('HeirlineRecording', { clear = true })
api.nvim_create_autocmd('RecordingEnter', {
  group = recording_group,
  callback = function()
    recording_reg = reg_recording()
    vim.schedule(function() nvim_command('redrawstatus') end)
  end,
})
api.nvim_create_autocmd('RecordingLeave', {
  group = recording_group,
  callback = function()
    recording_reg = ''
    vim.schedule(function() nvim_command('redrawstatus') end)
  end,
})

local lsp_name_cache = {}
local lsp_cache_group = api.nvim_create_augroup('HeirlineLspNameCache', { clear = true })
api.nvim_create_autocmd({ 'LspAttach', 'LspDetach' }, {
  group = lsp_cache_group,
  callback = function(args) lsp_name_cache[args.buf] = nil end,
})

local function get_active_lsp_text(bufnr)
  local cached = lsp_name_cache[bufnr]
  if cached ~= nil then return cached end

  _lsp_args.bufnr = bufnr
  local clients = vim.lsp.get_clients(_lsp_args)
  local count = #clients
  if count == 0 then
    lsp_name_cache[bufnr] = ''
    return ''
  end

  local max_show = 2
  local limit = count > max_show and max_show or count
  local names = {}
  for i = 1, limit do
    names[i] = clients[i].name
  end

  local text = '   ' .. table.concat(names, ' | ') .. ' '
  if count > max_show then
    text = text:sub(1, -2) .. ' (+' .. (count - max_show) .. ') '
  end

  lsp_name_cache[bufnr] = text
  return text
end

-- 1. Vi Mode
local ViMode = {
  -- Check live mode instead of relying solely on ModeChanged, since which-key
  -- intercepts v/V/d in getcharstr() before ModeChanged fires.
  update = function(self)
    return self.mode ~= nvim_get_mode().mode
  end,
  init = function(self)
    self.mode = nvim_get_mode().mode
    self.mode_color = mode_colors[self.mode] or 'normal'
  end,
  static = { mode_names = colors.mode_names },
  {
    provider = function(self)
      return '  ' .. (self.mode_names[self.mode] or self.mode) .. ' '
    end,
    hl = function(self) return { fg = 'bg', bg = self.mode_color, bold = true } end,
  },
  {
    provider = '',
    hl = function(self) return { fg = self.mode_color, bg = 'bright_bg' } end,
  },
  {
    provider = '',
    hl = { fg = 'bright_bg', bg = 'section_bg' }
  }
  --  - default : "" "" Will only work for default Statusline Theme
  --  - "round" : "" "" Will only work for default and minimal Statusline Theme
  --  - "block" : "█" "█" Will only work for default and minimal Statusline Theme
  --  - "arrow" : "" "" Will only work for default Statusline Theme
  -- { left = '', right = '' },
  -- { left = '', right = '' }
}

-- 2. Diagnostics
local Diagnostics = {
  condition = conditions.has_diagnostics,
  update = { 'DiagnosticChanged', 'BufEnter' },
  init = function(self)
    local counts = vim.diagnostic.count(0)
    self.errors = counts[vim.diagnostic.severity.ERROR] or 0
    self.warns = counts[vim.diagnostic.severity.WARN] or 0
    self.info = counts[vim.diagnostic.severity.INFO] or 0
    self.hints = counts[vim.diagnostic.severity.HINT] or 0
  end,
  hl = { bg = 'section_bg' },
  { provider = ' ' },
  { provider = function(self) return self.errors > 0 and (' ' .. self.errors .. ' ') or '' end, hl = { fg = 'diag_error' } },
  { provider = function(self) return self.warns > 0 and (' ' .. self.warns .. ' ') or '' end, hl = { fg = 'diag_warn' } },
  { provider = function(self) return self.info > 0 and (' ' .. self.info .. ' ') or '' end, hl = { fg = 'diag_info' } },
  { provider = function(self) return self.hints > 0 and (' ' .. self.hints .. ' ') or '' end, hl = { fg = 'diag_hint' } },
}

local DiagSep = { provider = '', hl = { fg = 'section_bg', bg = 'bg' } }

-- 3. Git Status
local Git = {
  condition = function()
    return vim.b.minidiff_summary ~= nil or (vim.b.my_git_branch and vim.b.my_git_branch ~= '')
  end,
  init = function(self)
    self.summary = vim.b.minidiff_summary or {}
    self.branch = vim.b.my_git_branch or ''
  end,
  {
    provider = function(self)
      return self.branch == '' and '' or (' 󰘬 ' .. self.branch .. ' ')
    end,
    hl = { fg = 'git_branch', bold = false },
  },
  {
    condition = function(self) return (self.summary.add or 0) > 0 end,
    provider = function(self) return '  ' .. self.summary.add .. ' ' end,
    hl = { fg = 'git_add' },
  },
  {
    condition = function(self) return (self.summary.change or 0) > 0 end,
    provider = function(self) return '  ' .. self.summary.change .. ' ' end,
    hl = { fg = 'git_change' },
  },
  {
    condition = function(self) return (self.summary.delete or 0) > 0 end,
    provider = function(self) return '  ' .. self.summary.delete .. ' ' end,
    hl = { fg = 'git_del' },
  },
  { provider = ' ' },
}

local Align = { provider = '%=' }

-- 4. Macro Recording
local MacroRecording = {
  condition = function() return recording_reg ~= '' end,
  update = { 'RecordingEnter', 'RecordingLeave' },
  { provider = '', hl = { fg = 'replace', bg = 'bg' } },
  {
    provider = function() return ' 󰑋 REC @' .. recording_reg .. ' ' end,
    hl = { fg = 'bg', bg = 'replace', bold = true },
  },
  { provider = '', hl = { fg = 'replace', bg = 'bg' } },
}

-- 5. Active LSP
local ActiveLSP = {
  update = { 'LspAttach', 'LspDetach', 'BufEnter' },
  provider = function()
    return get_active_lsp_text(nvim_get_current_buf())
  end,
  hl = { fg = 'lsp_name', bold = true, bg = 'bg' },
}

-- 5. Python Venv
local Venv = {
  condition = function() return vim.bo.filetype == 'python' end,
  update = { 'BufEnter', 'DirChanged' },
  provider = function()
    if not package.loaded['venv-selector'] then return '' end
    local venv = require('venv-selector').venv()
    if not venv then return '' end
    local venv_name = vim.fs.basename(venv)
    return '  ' .. venv_name
  end,
  hl = { fg = 'venv_name', bg = 'bg' },
}

-- 6. Location And Time (optimized clock)
local function get_time_str()
  local hour = tonumber(os.date('%H'))
  local ampm = hour < 12 and 'AM' or 'PM'
  return '  ' .. os.date('%I:%M ') .. ampm .. ' '
end

local cached_time = get_time_str()

local function setup_time_updater()
  async.run('HeirlineClock', function()
    while true do
      cached_time = get_time_str()
      local current_seconds = tonumber(os.date('%S'))
      async.sleep((60 - current_seconds) * 1000)
      vim.schedule(function()
        local stl = require('heirline').statusline
        if stl and stl.__redraw then
          stl.__redraw()
        else
          nvim_command('redrawstatus')
        end
      end)
    end
  end)
end
setup_time_updater()

local LocationAndTime = {
  init = function(self)
    self.mode = nvim_get_mode().mode
    self.mode_color = mode_colors[self.mode] or 'normal'
  end,
  { provider = '', hl = { fg = 'section_bg', bg = 'bg' } },
  { provider = '  %l:%c ', hl = function(self) return { fg = self.mode_color, bg = 'section_bg' } end },
  { provider = '', hl = function(self) return { fg = self.mode_color, bg = 'section_bg' } end },
  {
    provider = function() return cached_time end,
    hl = function(self) return { fg = 'bg', bg = self.mode_color, bold = true } end,
  }
}

-- 7. Assembly StatusLine
local DISABLED_FT = {
  snacks_dashboard = true,
}

local StatusLine = {
  fallthrough = false,
  {
    condition = function() return DISABLED_FT[vim.bo.filetype] end,
    provider = '',
  },
  {
    ViMode,
    Diagnostics,
    DiagSep,
    Git,
    Align,
    MacroRecording,
    Align,
    Venv,
    ActiveLSP,
    LocationAndTime,
  }
}

return StatusLine
