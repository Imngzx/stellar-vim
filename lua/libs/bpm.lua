local api = vim.api
local fn = vim.fn
local nvim_buf_delete = api.nvim_buf_delete
local nvim_buf_is_valid = api.nvim_buf_is_valid
local nvim_get_current_buf = api.nvim_get_current_buf
local nvim_get_current_tabpage = api.nvim_get_current_tabpage
local nvim_list_tabpages = api.nvim_list_tabpages
local jobwait = fn.jobwait
local win_findbuf = fn.win_findbuf

local M = {}
local _bpm

function M.get()
  if not _bpm then
    pcall(function() _bpm = require('bpm') end)
  end
  return _bpm
end

function M.is_available()
  return M.get() ~= nil
end

function M.call(fn_name, ...)
  local bpm = M.get()
  if bpm and bpm[fn_name] then
    return bpm[fn_name](...)
  end
end

--- Detach buffer from the current tab; wipe it if no other tab or window holds it.
--- Running terminal buffers are only detached (use `<leader>bD` / `evict` to kill them).
---@param buf? integer
function M.close(buf)
  local bpm = M.get()
  if not bpm then return end

  if not buf or buf == 0 then
    buf = nvim_get_current_buf()
  end
  if not nvim_buf_is_valid(buf) then return end

  local bo = vim.bo[buf]
  -- Let bpm.detach report the unsaved-buffer error without deleting.
  if bo.modifiable and bo.modified then
    bpm.detach(buf)
    return
  end

  local keep_running_term = bo.buftype == 'terminal'
    and bo.channel > 0
    and jobwait({ bo.channel }, 0)[1] == -1

  bpm.detach(buf)

  if keep_running_term then return end
  if not nvim_buf_is_valid(buf) then return end
  -- Guard against buffers actively displayed in another tab's window
  if #win_findbuf(buf) > 0 then return end

  local cur_tab = nvim_get_current_tabpage()
  local tabs = nvim_list_tabpages()
  for i = 1, #tabs do
    local tab = tabs[i]
    if tab ~= cur_tab then
      local attached = bpm.get_attached_buf(tab)
      for j = 1, #attached do
        if attached[j] == buf then
          return
        end
      end
    end
  end

  pcall(nvim_buf_delete, buf, { force = true })
end

return M