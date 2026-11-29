local group = vim.api.nvim_create_augroup("ExternalFileRefresh", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold" }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("silent! checktime") end
  end,
})

-- Reuse the native yank feedback instead of adding an animation plugin.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("lazyvim_highlight_yank", {clear=true}),
  callback = function()
    if vim.g.visual_yank ~= false and vim.bo.buftype == "" and vim.bo.filetype ~= "bigfile" then
      vim.hl.on_yank({higroup="Visual", timeout=170})
    end
  end,
})
