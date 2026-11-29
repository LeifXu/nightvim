-- A directory argument opens a useful project file, not an automatic sidebar.
local M = {}
function M.setup()
  if vim.fn.argc() ~= 1 or vim.fn.isdirectory(vim.fn.argv(0)) ~= 1 then return end
  local dir = vim.fn.fnamemodify(vim.fn.argv(0), ':p')
  vim.cmd.cd(vim.fn.fnameescape(dir))
  local file
  for _,name in ipairs({'README.md','main.go','go.mod','package.json','pyproject.toml'}) do
    if vim.fn.filereadable(dir..name) == 1 then file = dir..name; break end
  end
  if not file then
    for _,name in ipairs(vim.fn.readdir(dir)) do
      if name:sub(1,1) ~= '.' and vim.fn.filereadable(dir..name) == 1 then file = dir..name; break end
    end
  end
  vim.cmd('argdelete *')
  if file then vim.cmd('argadd '..vim.fn.fnameescape(file)) end
  vim.api.nvim_create_autocmd('VimEnter', { once = true, nested = true, callback = function()
    local old = vim.api.nvim_get_current_buf()
    if file then vim.cmd.edit(vim.fn.fnameescape(file)) else vim.cmd.enew() end
    if old ~= vim.api.nvim_get_current_buf() and vim.api.nvim_buf_is_valid(old)
      and not vim.bo[old].modified and vim.fn.isdirectory(vim.api.nvim_buf_get_name(old)) == 1 then
      vim.api.nvim_buf_delete(old, {})
    end
  end })
end
return M
