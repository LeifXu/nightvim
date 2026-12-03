local group = vim.api.nvim_create_augroup("ExternalFileRefresh", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = group,
  callback = function()
    if vim.fn.getcmdwintype() == "" and vim.bo.buftype == "" then
      vim.cmd("silent! checktime")
    end
  end,
})

-- Reuse the native yank feedback instead of adding an animation plugin.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("lazyvim_highlight_yank", {clear=true}),
  callback = function()
    if vim.g.visual_yank ~= false and vim.bo.buftype == "" and vim.bo.filetype ~= "bigfile" then
      local hl = vim.api.nvim_get_hl(0, { name = "YankHighlight" })
      vim.hl.on_yank({ higroup = next(hl) ~= nil and "YankHighlight" or "IncSearch", timeout = 150 })
    end
  end,
})
