return {
  { "neovim/nvim-lspconfig", opts = { servers = { bashls = {}, basedpyright = { mason = false, cmd = { vim.fn.expand("~/.local/share/nvim/tools/node_modules/.bin/basedpyright-langserver"), "--stdio" } } } } },
  { "mason-org/mason.nvim", opts = function(_, opts)
    opts.ensure_installed = vim.tbl_filter(function(n) return n ~= "sqlfluff" end, opts.ensure_installed or {})
    vim.list_extend(opts.ensure_installed, { "prettier", "bash-language-server", "shfmt", "sql-formatter" })
  end },
  { "mfussenegger/nvim-lint", opts = function(_, opts)
    for _,ft in ipairs({ "sql", "mysql", "plsql" }) do opts.linters_by_ft[ft] = {} end
  end },
  { "stevearc/conform.nvim", opts = function(_, opts)
    opts.formatters_by_ft.sh = { "shfmt" }
    for _,ft in ipairs({ "sql", "mysql", "plsql" }) do opts.formatters_by_ft[ft] = { "sql_formatter" } end
  end },
  { "folke/snacks.nvim", opts = { picker = { sources = {
    files = { exclude = { "**/node_modules/**", "**/dist/**", "**/.venv/**", "**/.git/**" } },
    grep = { exclude = { "**/node_modules/**", "**/dist/**", "**/.venv/**", "**/.git/**" } },
  } } } },
  { "iamcco/markdown-preview.nvim", enabled = false },
}
