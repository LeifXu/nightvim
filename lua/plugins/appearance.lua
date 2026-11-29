-- One eligibility rule keeps animation out of shells, pickers, floats and large files.
local function code(buf, win)
  buf, win = buf or vim.api.nvim_get_current_buf(), win or vim.api.nvim_get_current_win()
  return vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_win_is_valid(win)
    and vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "" and vim.bo[buf].filetype ~= "bigfile"
    and vim.api.nvim_win_get_config(win).relative == ""
    and not vim.b[buf].productivity_special and not vim.w[win].productivity_special and not vim.wo[win].diff
    and vim.api.nvim_buf_line_count(buf) < 10000

end
local function scope_code(buf, win)
  return code(buf, win) and vim.bo[buf].filetype ~= "markdown"
end
local function smear_sync()
  local smear = package.loaded.smear_cursor
  if not smear then return end
  local enabled = vim.g.visual_smear ~= false and code()
  if smear.enabled ~= enabled then smear.enabled = enabled end
end
local function dropbar_toggle()
  vim.g.visual_dropbar = vim.g.visual_dropbar == false
  for _,win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].winbar:find("v:lua.dropbar", 1, true) then vim.wo[win].winbar = "" end
    if vim.g.visual_dropbar then
      require("dropbar.utils.bar").attach(vim.api.nvim_win_get_buf(win),win)
    end
  end
end
return {
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight-night" } },
  { "folke/tokyonight.nvim", opts = {
    on_highlights = function(hl, c)
      hl.SnacksIndent = { fg = c.bg_highlight }
      hl.SnacksIndentScope = { fg = c.comment }
      hl.LspReferenceText = { bg = c.bg_highlight }
      hl.LspReferenceRead = { bg = c.bg_highlight }
      hl.LspReferenceWrite = { bg = c.bg_highlight }
    end,
  } },
  { "folke/snacks.nvim", opts = {
    animate = { enabled = true },
    scroll = {
      enabled = true,
      animate = { duration = { step = 8, total = 120 }, easing = "linear" },
      animate_repeat = { delay = 100, duration = { step = 4, total = 40 }, easing = "linear" },
      filter = function(buf) return vim.g.snacks_scroll ~= false and vim.b[buf].snacks_scroll ~= false and code(buf) end,
    },
    indent = {
      enabled = true, animate = { enabled = false },
      indent = { char = "│", hl = "SnacksIndent" },
      scope = { enabled = true, char = "│", hl = "SnacksIndentScope", underline = false, only_current = true },
      chunk = { enabled = false },
      filter = function(buf,win) return vim.g.snacks_indent ~= false and vim.b[buf].snacks_indent ~= false and scope_code(buf,win) end,
    },
    words = {
      enabled = true, debounce = 250, modes = { "n" }, notify_end = false,
      filter = function(buf) return vim.g.snacks_words ~= false and vim.b[buf].snacks_words ~= false and code(buf) end,
    },
    dim = {
      enabled = false,
      animate = { enabled = true, duration = { step = 8, total = 100 }, easing = "outQuad" },
      filter = function(buf) return vim.g.snacks_dim ~= false and vim.b[buf].snacks_dim ~= false and scope_code(buf) end,
    },
    zen = {
      toggles = { dim = false, git_signs = false },
      win = { width = 110 },
    },
  }, keys = {
    { "<leader>uW", function() if Snacks.words.enabled then Snacks.words.disable() else Snacks.words.enable() end end, desc = "Toggle symbol highlights" },
  } },
  {
    "sphamba/smear-cursor.nvim",
    opts = {
      enabled = false, cursor_color = "none", hide_target_hack = false,
      smear_between_buffers = false, smear_between_neighbor_lines = true,
      smear_insert_mode = false, smear_replace_mode = false, smear_terminal_mode = false, smear_to_cmd = false,
      stiffness = 0.75, trailing_stiffness = 0.55, damping = 0.9,
      max_length = 12, time_interval = 17, particles_enabled = false,
      filetypes_disabled = { "snacks_terminal", "snacks_picker_list", "snacks_picker_input", "snacks_dashboard", "help", "lazy", "mason", "Trouble", "grug-far" },
    },
    config = function(_,opts)
      require("smear_cursor").setup(opts)
      local group = vim.api.nvim_create_augroup("VisualSmearEligibility", {clear=true})
      vim.api.nvim_create_autocmd({"BufEnter","WinEnter","TermEnter","FileType"},{group=group,callback=function() smear_sync(); vim.schedule(smear_sync) end})
      smear_sync()
      vim.schedule(smear_sync)
      -- Keep the plugin's command consistent with the independent preference.
      vim.api.nvim_create_user_command("SmearCursorToggle",function()
        vim.g.visual_smear = vim.g.visual_smear == false; smear_sync()
      end,{force=true})
    end,
    keys = {
      { "<leader>uM", function() vim.cmd.SmearCursorToggle() end, desc = "Toggle cursor trail" },
    },
  },
  {
    "Bekaboo/dropbar.nvim", event = { "BufReadPost", "BufNewFile" },
    opts = {
      icons = {
        enable = true,
        kinds = { dir_icon = function() return "" end, file_icon = function() return "" end },
        ui = { bar = { separator = " › " } },
      },
      bar = {
        enable = function(buf,win)
          return vim.g.visual_dropbar ~= false and code(buf,win)
            and vim.api.nvim_buf_get_name(buf) ~= ""
            and (vim.wo[win].winbar == "" or vim.wo[win].winbar:find("v:lua.dropbar",1,true) ~= nil)
        end,
        update_debounce = 60, hover = false, truncate = true,
      },
      sources = { path = { max_depth = 3, unique = false, relative_to = function() return vim.fn.getcwd() end } },
    },
    keys = {
      { "<leader>cB", function() require("dropbar.api").pick() end, desc = "Pick breadcrumb / symbol" },
      { "<leader>uB", dropbar_toggle, desc = "Toggle breadcrumbs" },
    },
  },
  { "akinsho/bufferline.nvim", opts = { options = {
    max_name_length = 22, truncate_names = true, tab_size = 20,
    show_buffer_icons = false, colored_icons = false,
    diagnostics_indicator = function(count,level) return (level == "error" and " E" or " W") .. count end,
  }, highlights = { buffer_selected = { bold = true, italic = false } } } },
}
