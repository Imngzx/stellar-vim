local M = {}

local api = vim.api
local cmd = vim.cmd
local levels = vim.log.levels

local TITLE = 'Stellar:Multicursor'

local ns_mc
local mcursor

---@return table
local function get_mcursor()
  if not mcursor then
    mcursor = require('vim._core.mcursor')
  end
  return mcursor
end

---@param msg string
---@param level? integer
local function emit(msg, level)
  vim.notify(msg, level or levels.INFO, { title = TITLE })
end

local function clear_multicursors()
  if not get_mcursor().active() then
    emit('No active multicursors')
    return
  end
  ns_mc = ns_mc or api.nvim_create_namespace('nvim.multicursor')
  api.nvim_buf_clear_namespace(0, ns_mc, 0, -1)
  emit('Multicursors cleared')
end

local function toggle_follow_mode()
  local count = vim.v.count
  cmd('normal! ' .. (count > 0 and count or '') .. 'q=')
  emit('Follow mode is ' .. (vim.bo.follow and '`ON`' or '`OFF`'))
end

---@param fmt string
local function insert_numbers(fmt)
  local mc = get_mcursor()
  if not mc.active() then
    emit('No active multicursors', levels.WARN)
    return
  end
  local start = vim.v.count > 0 and vim.v.count or 1
  mc.number(start, 1, fmt)
end

---@param forward boolean
---@param remove boolean
local function jump_cursor(forward, remove)
  local mc = get_mcursor()
  if not mc.active() then
    return
  end
  mc.jump(forward, vim.v.count1)
  if remove then
    cmd('normal! 2Q')
  end
end

local function setup_keymaps()
  local map = vim.keymap.set

  map('n', '<leader>jc', clear_multicursors, { desc = 'Multicursor: clear all' })
  map('n', '<leader>jf', toggle_follow_mode, { desc = 'Multicursor: toggle follow mode' })

  map('n', '<leader>ji', function() insert_numbers('%d') end,
    { desc = 'Multicursor: insert numbers 1,2,3...' })
  map('n', '<leader>jI', function() insert_numbers('%03d') end,
    { desc = 'Multicursor: insert padded numbers 001,002...' })

  map('n', '<leader>jj', function() jump_cursor(true, false) end,
    { desc = 'Multicursor: jump to next cursor' })
  map('n', '<leader>jk', function() jump_cursor(false, false) end,
    { desc = 'Multicursor: jump to prev cursor' })
  map('n', '<leader>jJ', function() jump_cursor(true, true) end,
    { desc = 'Multicursor: jump to next cursor & remove' })
  map('n', '<leader>jK', function() jump_cursor(false, true) end,
    { desc = 'Multicursor: jump to prev cursor & remove' })
end

function M.setup()
  setup_keymaps()
end

return M
