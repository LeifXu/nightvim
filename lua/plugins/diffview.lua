return {
  {
    "sindrets/diffview.nvim", cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>gV", "<cmd>DiffviewOpen<cr>", desc = "Review working tree (Diffview)" },
      { "<leader>gF", "<cmd>DiffviewFileHistory %<cr>", desc = "Current file history (Diffview)" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Repository history (Diffview)" },
    },
    opts = function()
      local a = require("diffview.actions")
      local close = function() vim.cmd.DiffviewClose() end
      local navigation = {
        { "n", "q", close, {desc="Close Diffview and return"} },
        { "n", "<tab>", a.select_next_entry, {desc="Next changed file"} },
        { "n", "<s-tab>", a.select_prev_entry, {desc="Previous changed file"} },
        { "n", "g?", a.help("view"), {desc="Diffview keys"} },
      }
      local panel = vim.deepcopy(navigation)
      vim.list_extend(panel, {
        { "n", "<cr>", a.select_entry, {desc="Review selected entry"} },
        { "n", "l", a.select_entry, {desc="Open entry"} },
        { "n", "h", a.close_fold, {desc="Close fold"} },
        { "n", "o", a.select_entry, {desc="Open entry"} },
      })
      return {
        use_icons = false, enhanced_diff_hl = false,
        view = {
          default = {layout="diff2_horizontal",disable_diagnostics=true},
          merge_tool = {layout="diff3_horizontal",disable_diagnostics=true},
          file_history = {layout="diff2_horizontal",disable_diagnostics=true},
        },
        file_panel = {win_config={position="left",width=30}},
        file_history_panel = {win_config={position="left",width=30}},
        -- Review-first: no staging, reset/restore or conflict-resolution hotkeys.
        keymaps = {disable_defaults=true,view=navigation,file_panel=panel,file_history_panel=panel},
        hooks = {diff_buf_win_enter=function(_,win)
          vim.w[win].productivity_special=true
          vim.wo[win].winbar=""
          if package.loaded.smear_cursor then require('smear_cursor').enabled=false end
        end},
      }
    end,
  },
}
