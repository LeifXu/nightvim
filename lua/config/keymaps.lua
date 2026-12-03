vim.keymap.set({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to Windows clipboard" })
vim.keymap.set("n", "<leader>p", '"+p', { desc = "Paste Windows clipboard" })
vim.keymap.set("x", "<leader>p", '"+P', { desc = "Paste Windows clipboard" })

-- Discard unqualified deletes and changes so p still pastes the last copy.
local editing_keys = {
  d = "Delete",
  D = "Delete",
  x = "Delete",
  X = "Delete",
  ["<Del>"] = "Delete",
  c = "Change",
  C = "Change",
}
for key, desc in pairs(editing_keys) do
  -- The native Delete key ignores the register prefix. Use x to honor it.
  local command = key == "<Del>" and "x" or key
  vim.keymap.set({ "n", "x" }, key, function()
    -- Harpoon uses dd followed by p to reorder its file list.
    if vim.v.register == '"' and vim.bo.filetype ~= "harpoon" then
      return '"_' .. command
    end
    return command
  end, { desc = desc, expr = true, silent = true })
end

-- Remove Neovim 0.11+/0.12 built-in gr* LSP mappings so `gr` triggers without timeoutlen delay.
for _, key in ipairs({ "gra", "gri", "grn", "grr", "grt", "grx" }) do
  pcall(vim.keymap.del, "n", key)
end
vim.keymap.set("n", "gr", function() Snacks.picker.lsp_references() end, { desc = "References" })

vim.keymap.set("i", "jk", "<Esc>", { desc = "Exit insert mode" })

local term = function() return require("workspace.terminals") end
local map = function(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { desc = desc, silent = true }) end
-- Replace all legacy terminal entry points with the same numbered registry.
for _,key in ipairs({ "<C-/>", "<C-_>" }) do
  for _,mode in ipairs({'n','t'}) do
    if vim.fn.maparg(key,mode) ~= '' then vim.keymap.del(mode,key) end
  end
end
map('n', '<leader>ft', function() term().toggle() end, 'Toggle shell')
map('n', '<leader>fT', function() term().select() end, 'Select shell')
map('n', '<leader>tt', function() term().toggle() end, 'Toggle terminal')
map({'n','t'}, '<A-t>', function() term().toggle() end, 'Toggle terminal')
map('n', '<leader>tn', function() term().create() end, 'New fish terminal')
map('n', '<leader>tl', function() term().select() end, 'Select terminal')
map('n', '<leader>tv', function() term().place('right') end, 'Terminal on right')
map('n', '<leader>th', function() term().place('bottom') end, 'Terminal at bottom')
map('n', '<leader>tr', function() term().rename() end, 'Rename terminal')
map('n', '<leader>tq', function() term().hide() end, 'Hide terminal (keep process)')
map('n', '<leader>tX', function() term().terminate() end, 'Terminate terminal (confirm)')
-- Esc/Ctrl-C/Ctrl-HJKL are passed directly to terminal applications.
map('t', '<F8>', function() term().return_editor() end, 'Leave terminal input and focus editor')
map('n', '<F8>', function() term().focus() end, 'Focus terminal input')
map('t', '<C-\\><C-n>', '<C-\\><C-n>', 'Terminal normal mode')
map('t', '<A-p>', function() vim.api.nvim_paste(vim.fn.getreg('+'), true, -1) end, 'Paste Windows clipboard')
map('n', '<leader>wv', '<C-w>v', 'Split vertically')
map('n', '<leader>ws', '<C-w>s', 'Split horizontally')
map('n', '<leader>wc', function() require('workspace.windows').close() end, 'Close window / hide terminal')
map('n', '<leader>wo', function() require('workspace.windows').only() end, 'Keep only current window')
map('n', '<leader>wm', function() require('workspace.windows').maximize() end, 'Maximize / restore sizes')
map('n', '<leader>w+', '<cmd>resize +3<cr>', 'Increase height')
map('n', '<leader>w-', '<cmd>resize -3<cr>', 'Decrease height')
map('n', '<leader>w>', '<cmd>vertical resize +5<cr>', 'Increase width')
map('n', '<leader>w<', '<cmd>vertical resize -5<cr>', 'Decrease width')
map('n', '<leader>w=', '<C-w>=', 'Equalize sizes')
map('n', '<leader>wD', '<cmd>diffthis<cr>', 'Diff current window')
map('n', '<leader>wd', '<cmd>diffoff!<cr>', 'End diff in all windows')
map('n', '<leader>bd', function()
  if vim.bo.buftype == 'terminal' then term().hide() else Snacks.bufdelete() end
end, 'Close file buffer / hide terminal')
map('n', '<leader>bo', function()
  local current = vim.api.nvim_get_current_buf()
  Snacks.bufdelete({filter=function(b) return b ~= current and vim.bo[b].buftype == '' end})
end, 'Close other file buffers (confirm unsaved)')
map('n', '<leader>bD', function()
  if vim.bo.buftype == 'terminal' then term().terminate() else vim.cmd.bdelete() end
end, 'Delete buffer / confirm terminal termination')

-- Function-row-free terminal controls. Esc and Ctrl-C remain untouched.
map({'n','t'}, '<A-o>', function() term().focus_toggle() end, 'Focus editor / terminal')
map('t', '<A-k>', function() term().resize(3, 'height') end, 'Grow terminal upward')
map('t', '<A-j>', function() term().resize(-3, 'height') end, 'Shrink terminal height')
map('t', '<A-l>', function() term().resize(5, 'width') end, 'Increase terminal width')
map('t', '<A-h>', function() term().resize(-5, 'width') end, 'Decrease terminal width')
map('n', '<leader>t+', function() term().resize(3) end, 'Grow terminal (remember size)')
map('n', '<leader>t-', function() term().resize(-3) end, 'Shrink terminal (remember size)')
map('n', '<leader>to', function() term().focus_toggle() end, 'Focus terminal input')

-- Explicit cwd scope includes recent-file history and open-file lists.
map('n', '<leader>e', function()
  local existing = Snacks.picker.get({source='explorer'})[1]
  if existing then existing:close() else Snacks.explorer({cwd=vim.fn.getcwd(), follow_file=false}) end
end, 'Explorer (current directory)')
map('n', '<leader>fe', function() Snacks.explorer({cwd=vim.fn.getcwd(),follow_file=false}) end, 'Explorer (current directory)')
map('n', '<leader><space>', function() Snacks.picker.files({cwd=vim.fn.getcwd()}) end, 'Files (current directory)')
map('n', '<leader>ff', function() Snacks.picker.files({cwd=vim.fn.getcwd()}) end, 'Files (current directory)')
map('n', '<leader>sg', function() Snacks.picker.grep({cwd=vim.fn.getcwd()}) end, 'Grep (current directory)')
map('n', '<leader>fr', function() Snacks.picker.recent({cwd=vim.fn.getcwd(),filter={cwd=true}}) end, 'Recent files (current directory)')
map('n', '<leader>,', function() Snacks.picker.buffers({cwd=vim.fn.getcwd(),filter={cwd=true}}) end, 'Buffers (current directory)')
map('n', '<leader>fb', function() Snacks.picker.buffers({cwd=vim.fn.getcwd(),filter={cwd=true}}) end, 'Buffers (current directory)')
map('n', '<leader>ce', function()
  vim.diagnostic.enable(true)
  vim.diagnostic.config({virtual_text={spacing=2,prefix='●',source='if_many'},virtual_lines={current_line=true},underline=true,update_in_insert=true})
  vim.diagnostic.show()
end, 'Enable inline diagnostics')

map('n', '<leader>uY', function()
  vim.g.visual_yank = vim.g.visual_yank == false
  vim.notify("复制高亮：" .. (vim.g.visual_yank and "已开启" or "已关闭"), vim.log.levels.INFO)
end, 'Toggle native yank highlight')

-- Keep LazyVim's Scratch keys, with project filtering and explicit named creation.
map('n','<leader>.',function() require('workspace.productivity').scratch_toggle() end,'Toggle project Scratch')
map('n','<leader>S',function() require('workspace.productivity').scratch_list() end,'Select project Scratch')
map('n','<leader>fN',function() require('workspace.productivity').scratch_new() end,'New named Scratch')
