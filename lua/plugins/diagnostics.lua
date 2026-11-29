return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        underline = true,
        update_in_insert = true,
        severity_sort = true,
        -- Keep errors visible on every line, including the cursor line.
        virtual_text = { spacing = 2, source = "if_many", prefix = "●" },
        virtual_lines = { current_line = true },
        float = { border = "rounded", source = true, focusable = true },
      },
      servers = {
        gopls = {
          -- Also support standalone Go files outside a module/repository.
          root_dir = function(buf, on_dir)
            local file = vim.api.nvim_buf_get_name(buf)
            on_dir(vim.fs.root(file, "go.work") or vim.fs.root(file, "go.mod")
              or vim.fs.root(file, ".git") or vim.fs.dirname(file))
          end,
          settings = { gopls = { hoverKind = "FullDocumentation" } },
        },
      },
    },
  },
}
