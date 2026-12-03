-- Small registry over Snacks terminals: one buffer/job per ID, independent of layout.
local M = { items = {}, serial = 0 }
local function live(t) return t and t:buf_valid() end
local function running(t)
  if not live(t) then return false end
  local job = vim.b[t.buf].terminal_job_id
  return job and vim.fn.jobwait({ job }, 0)[1] == -1
end
local function dimensions(t, position)
  t.opts.wo.winfixheight = position == "bottom"
  t.opts.wo.winfixwidth = position == "right"
  t.opts.position = position
  t.opts.width = position == "right" and (t.workspace_width or 0.4) or 0
  t.opts.height = position == "bottom" and (t.workspace_height or math.min(15, math.max(5, math.floor(vim.o.lines * 0.25)))) or 0
end
function M.current(running_only)
  local available = running_only and running or live
  local buf = vim.api.nvim_get_current_buf()
  for _, t in pairs(M.items) do if t.buf == buf and available(t) then return t end end
  local cwd = vim.fn.getcwd()
  local last = M.items[M.last]
  if last and last.workspace_cwd == cwd and available(last) then return last end
  for i=M.serial,1,-1 do
    local t=M.items[i]
    if t and t.workspace_cwd == cwd and available(t) then return t end
  end
  return nil
end
function M.return_editor()
  vim.cmd.stopinsert()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype == "" and vim.api.nvim_win_get_config(win).relative == "" then
      vim.api.nvim_set_current_win(win)
      return
    end
  end
end
local function terminal_winbar(id, label, cwd)
  local safe_label = label:gsub("%%", "%%%%")
  local safe_dir = vim.fn.fnamemodify(cwd, ":t"):gsub("%%", "%%%%")
  return (" %d · %s · %s "):format(id, safe_label, safe_dir)
end
local function hide_peers(position, except)
  for _,t in pairs(M.items) do
    if t ~= except and live(t) and t:valid() and t.opts.position == position then t:hide() end
  end
end
function M.create(name, position)
  hide_peers(position or "bottom")
  M.serial = M.serial + 1
  local id = M.serial
  local cwd = vim.fn.getcwd()
  local label = name or ({ "Shell", "Codex", "Tests" })[id] or "Shell"
  local t = Snacks.terminal.open(nil, {
    count = id, cwd = cwd, shell = { "/usr/bin/fish" },
    env = { STARSHIP_CONFIG = vim.fn.stdpath("config") .. "/starship-terminal.toml" },
    auto_insert = false, start_insert = false, auto_close = false,
    win = {
      position = position or "bottom", height = math.min(15, math.max(5, math.floor(vim.o.lines * 0.25))),
      width = position == "right" and 0.4 or 0, stack = false,
      wo = { winbar = terminal_winbar(id, label, cwd), scrolloff = 0 },
      bo = { buflisted = false, bufhidden = "hide", scrollback = 10000 },
      keys = { term_normal = false, q = "hide" },
    },
  })
  t.workspace_id, t.workspace_name, t.workspace_cwd = id, label, cwd
  M.items[id], M.last = t, id
  vim.cmd.startinsert()
  return t
end
function M.show(t, position)
  if not live(t) then return M.create(nil, position) end
  M.last = t.workspace_id
  if position and t.opts.position ~= position then
    t:hide() -- hide closes only the window; the buffer and job stay alive
    dimensions(t, position)
  end
  hide_peers(position or t.opts.position, t)
  t:show():focus()
  if running(t) then vim.cmd.startinsert() else vim.cmd.stopinsert() end
  return t
end
function M.toggle()
  local t = M.current(true)
  if not t then return M.create() end
  if t:valid() then t:hide(); M.return_editor() else M.show(t) end
end
-- Resize the terminal itself, even when invoked from an editor window.
function M.resize(delta, axis)
  local t = M.current()
  if not live(t) or not t:valid() then return end
  axis = axis or (t.opts.position == "right" and "width" or "height")
  if axis == "height" and t.opts.position ~= "bottom" then
    return vim.notify("右侧终端请用 Alt+h/l 调整宽度", vim.log.levels.INFO)
  end
  if axis == "width" and t.opts.position ~= "right" then
    return vim.notify("底部终端请用 Alt+j/k 调整高度", vim.log.levels.INFO)
  end
  if axis == "height" then
    local size = math.max(4, math.min(vim.o.lines - 8, vim.api.nvim_win_get_height(t.win) + delta))
    vim.api.nvim_win_set_height(t.win, size)
    t.workspace_height = vim.api.nvim_win_get_height(t.win)
    t.opts.height = t.workspace_height
  else
    local size = math.max(20, math.min(vim.o.columns - 20, vim.api.nvim_win_get_width(t.win) + delta))
    vim.api.nvim_win_set_width(t.win, size)
    t.workspace_width = vim.api.nvim_win_get_width(t.win)
    t.opts.width = t.workspace_width
  end
end
function M.focus() return M.show(M.current(true)) end
function M.focus_toggle()
  if vim.bo.buftype == "terminal" then M.return_editor() else M.focus() end
end
function M.place(position) return M.show(M.current(true), position) end
function M.hide()
  local t = M.current()
  if t then t:hide(); M.return_editor() end
end
function M.select()
  local items = {}
  for _,t in pairs(M.items) do if live(t) then items[#items+1] = t end end
  table.sort(items,function(a,b) return a.workspace_id < b.workspace_id end)
  if #items == 0 then return M.create() end
  vim.ui.select(items, { prompt = "终端（选择只切换，不新建）", format_item = function(t)
    return ("%d · %s · %s · %s"):format(t.workspace_id,t.workspace_name,running(t) and "运行中" or "已退出",t.workspace_cwd)
  end },function(t) if t then M.show(t) end end)
end
function M.rename()
  local t = M.current(); if not t then return end
  vim.ui.input({prompt="终端名称: ",default=t.workspace_name},function(name)
    if not name or name == "" then return end
    t.workspace_name = name
    t.opts.wo.winbar = terminal_winbar(t.workspace_id, name, t.workspace_cwd)
    if t:valid() then vim.wo[t.win].winbar = t.opts.wo.winbar end
  end)
end
function M.terminate()
  local t = M.current(); if not t then return end
  vim.ui.select({"取消", "终止进程并关闭"}, {prompt=("终止终端 %d · %s？运行中的任务会结束"):format(t.workspace_id,t.workspace_name)},function(choice)
    if choice ~= "终止进程并关闭" or not live(t) then return end
    local job = vim.b[t.buf].terminal_job_id
    if running(t) then vim.fn.jobstop(job) end
    t:close(); M.items[t.workspace_id]=nil
  end)
end
return M
