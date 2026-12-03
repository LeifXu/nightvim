local M = {}
local cached_raw_cwd, cached_cwd

local function normalized_cwd()
  local raw = vim.fn.getcwd()
  if raw ~= cached_raw_cwd then
    cached_raw_cwd = raw
    cached_cwd = vim.fs.normalize(vim.uv.fs_realpath(raw) or raw):gsub("/+$", "")
  end
  return cached_cwd
end

function M.contains(file)
  if not file or file == "" then
    return false
  end
  local cwd = normalized_cwd()
  file = vim.fs.normalize(vim.uv.fs_realpath(file) or vim.fn.fnamemodify(file, ":p"))
  return file == cwd or file:sub(1, #cwd + 1) == cwd .. "/"
end

return M
