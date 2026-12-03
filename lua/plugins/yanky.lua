return {
  {
    "gbprod/yanky.nvim",
    opts = {
      -- Keep Vim's yank history separate from the Windows clipboard.
      system_clipboard = { sync_with_ring = false },
      ring = { sync_with_numbered_registers = false },
      -- Native yank highlighting remains controlled by Space uY.
      highlight = { on_yank = false, on_put = true },
    },
    keys = function(_, keys)
      -- Space p already pastes from Windows in Normal and Visual modes.
      -- Keep Visual p from overwriting the default register/yank history.
      keys = vim.tbl_filter(function(key) return key[1] ~= "<leader>p" and key[1] ~= "p" end, keys)
      keys[#keys + 1] = { "p", "<Plug>(YankyPutAfter)", mode = "n", desc = "Put Text After Cursor" }
      keys[#keys + 1] = { "p", "<Plug>(YankyPutBefore)", mode = "x", desc = "Put Text Without Yanking" }
      keys[#keys + 1] = {
        "<leader>sy",
        function() Snacks.picker.yanky() end,
        desc = "Yank history",
      }
      return keys
    end,
  },
}
