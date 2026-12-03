local M = {}

function M.maximize()
  local tab = vim.api.nvim_get_current_tabpage()
  if M.saved and M.saved.tab == tab then
    pcall(vim.cmd, M.saved.restore)
    M.saved = nil
  else
    M.saved = { tab = tab, restore = vim.fn.winrestcmd() }
    vim.cmd("wincmd _")
    vim.cmd("wincmd |")
  end
end

function M.close()
  if vim.bo.buftype == "terminal" then
    require("workspace.terminals").hide()
  else
    pcall(vim.cmd.close)
  end
end

function M.only()
  local current = vim.api.nvim_get_current_win()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= current and vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_config(w).relative == "" then
      pcall(vim.api.nvim_win_close, w, false)
    end
  end
end

return M
