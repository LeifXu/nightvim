return {
  { "folke/snacks.nvim", opts = {
    dashboard = { enabled = false },
    explorer = { replace_netrw = false, trash = false }, -- built-in confirmations retained
    terminal = { shell = { "/usr/bin/fish" }, win = { keys = { term_normal = false } } },
    picker = { sources = { explorer = {
      hidden = true, ignored = false, follow_file = false,
      exclude = { ".git", "node_modules", ".venv", "dist" },
      layout = { preset = "sidebar", preview = false, layout = {
        width = function() return math.max(1, math.min(30, math.floor(vim.o.columns / 3))) end,
        min_width = 1,
      } },
      win = { list = { keys = { ["<c-t>"] = false } } },
    } } },
  } },
  { "akinsho/bufferline.nvim", opts = { options = {
    always_show_bufferline = false, show_close_icon = false, show_buffer_close_icons = false,
    diagnostics = "nvim_lsp", separator_style = "thin",
    custom_filter = function(buf) return vim.bo[buf].buftype == "" and require("workspace.scope").contains(vim.api.nvim_buf_get_name(buf)) end,
  } } },
  { "folke/which-key.nvim", opts = { spec = {
    { "<leader>t", group = "终端" },
  } } },
}
