local M = {}
function M.contains(file)
  if not file or file == "" then return false end
  local cwd = vim.fs.normalize(vim.uv.fs_realpath(vim.fn.getcwd()) or vim.fn.getcwd()):gsub("/+$", "")
  file = vim.fs.normalize(vim.uv.fs_realpath(file) or vim.fn.fnamemodify(file, ":p"))
  return file == cwd or file:sub(1, #cwd + 1) == cwd .. "/"
end
return M
