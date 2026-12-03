vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"
vim.g.autoformat = true -- format editor saves; external reloads do not trigger formatting
vim.opt.clipboard = "" -- preserve native delete/change registers
vim.opt.termguicolors = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.mouse = "a"
vim.opt.autoread = true
vim.opt.encoding = "utf-8"
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.shell = "/bin/bash"
-- Windows clipboard without implicit unnamedplus.
vim.g.clipboard = {
  name = "WSL Windows",
  copy = { ["+"] = { "powershell.exe", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[Console]::InputEncoding = [System.Text.UTF8Encoding]::new(); $text = [Console]::In.ReadToEnd(); Set-Clipboard -Value $text" }, ["*"] = { "powershell.exe", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[Console]::InputEncoding = [System.Text.UTF8Encoding]::new(); $text = [Console]::In.ReadToEnd(); Set-Clipboard -Value $text" } },
  paste = {
    ["+"] = { "powershell.exe", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new(); (Get-Clipboard -Raw) -replace '\r',''" },
    ["*"] = { "powershell.exe", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new(); (Get-Clipboard -Raw) -replace '\r',''" },
  },
  cache_enabled = 0,
}

vim.g.lazyvim_picker = "snacks"
vim.g.lazyvim_explorer = "snacks"
vim.opt.hidden = true
vim.opt.splitkeep = "screen"
vim.opt.pumblend = 0 -- keep popup menus crisp and consistent with floating windows

-- Restore persisted light/dark mode before the colorscheme loads.
do
  local ok, lines = pcall(vim.fn.readfile, vim.fn.stdpath("state") .. "/theme-mode")
  if ok and (lines[1] == "light" or lines[1] == "dark") then
    vim.opt.background = lines[1]
  else
    vim.opt.background = "dark"
  end
end

-- File navigation follows :pwd rather than an automatically detected parent repository.
vim.g.root_spec = { "cwd" }
