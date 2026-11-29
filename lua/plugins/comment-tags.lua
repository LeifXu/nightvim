-- Semantic comment tags. Keep the colon so ordinary prose is not highlighted.
return {
  {
    "folke/todo-comments.nvim",
    opts = {
      merge_keywords = true,
      keywords = {
        TODO = { icon = "T ", color = "info", alt = { "todo" } },
        HACK = { icon = "H ", color = "warning", alt = { "hack" } },
        ERROR = { icon = "E ", color = "error", alt = { "ERR", "error", "err" } },
        BUG = { icon = "B ", color = "error", alt = { "bug" } },
        -- BUG has its own category instead of being an alias of FIX.
        FIX = { alt = { "FIXME", "FIXIT", "ISSUE", "fix", "fixme", "fixit", "issue" } },
      },
      highlight = { multiline = false, comments_only = true },
      -- Match the same optional whitespace before ':' in highlighting and search.
      search = { pattern = [[\b(KEYWORDS)\s*:]] },
    },
    keys = {
      {
        "<leader>sE",
        function()
          Snacks.picker.todo_comments({
            cwd = vim.fn.getcwd(),
            keywords = { "ERROR", "ERR", "error", "err", "BUG", "bug", "FIX", "FIXME", "FIXIT", "ISSUE", "fix", "fixme", "fixit", "issue" },
          })
        end,
        desc = "Error / bug / fix comment tags",
      },
    },
  },
}
