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

-- File navigation follows :pwd rather than an automatically detected parent repository.
vim.g.root_spec = { "cwd" }
