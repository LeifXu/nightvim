return {
  {
    "nvim-neotest/neotest",
    keys = function(_, keys)
      for i, mapping in ipairs(keys) do
        if type(mapping) == "table" and vim.startswith(mapping[1], "<leader>t") then
          keys[i] = vim.deepcopy(mapping)
          keys[i][1] = mapping[1]:gsub("^<leader>t", "<leader>T")
        end
      end
    end,
  },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    keys = function(_, keys)
      for i, mapping in ipairs(keys) do
        if type(mapping) == "table" and mapping[1] == "<leader>td" then
          keys[i] = vim.deepcopy(mapping)
          keys[i][1] = "<leader>Td"
        end
      end
    end,
  },
}
