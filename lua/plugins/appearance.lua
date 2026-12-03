-- One eligibility rule keeps animation out of shells, pickers, floats and large files.
local function code(buf, win)
  buf, win = buf or vim.api.nvim_get_current_buf(), win or vim.api.nvim_get_current_win()
  return vim.api.nvim_buf_is_valid(buf)
    and vim.api.nvim_win_is_valid(win)
    and vim.bo[buf].buftype == ""
    and vim.bo[buf].filetype ~= ""
    and vim.bo[buf].filetype ~= "bigfile"
    and vim.api.nvim_win_get_config(win).relative == ""
    and not vim.b[buf].productivity_special
    and not vim.w[win].productivity_special
    and not vim.wo[win].diff
    and vim.api.nvim_buf_line_count(buf) < 10000
end

local function scope_code(buf, win)
  return code(buf, win) and vim.bo[buf].filetype ~= "markdown"
end

local function current_catppuccin_flavour()
  local name = vim.g.colors_name or ""
  if not name:find("catppuccin") then
    return nil
  end
  return name:match("^catppuccin%-(.+)$") or (vim.o.background == "light" and "latte" or "mocha")
end

-- Cursor trail defaults to off for a calm, artifact-free terminal look; toggle anytime via <leader>uM.
local function smear_sync()
  local smear = package.loaded.smear_cursor
  if not smear then
    return
  end
  local enabled = vim.g.visual_smear == true and code()
  if smear.enabled ~= enabled then
    smear.enabled = enabled
  end
end

local function dropbar_toggle()
  vim.g.visual_dropbar = vim.g.visual_dropbar == false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].winbar:find("v:lua.dropbar", 1, true) then
      vim.wo[win][0].winbar = ""
    end
    if vim.g.visual_dropbar then
      require("dropbar.utils.bar").attach(vim.api.nvim_win_get_buf(win), win)
    end
  end
  vim.notify("路径导航：" .. (vim.g.visual_dropbar and "已开启" or "已关闭"), vim.log.levels.INFO)
end

local function lsp_client_names()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ""
  end
  local names, seen = {}, {}
  for _, client in ipairs(clients) do
    if client.name ~= "copilot" and not seen[client.name] then
      seen[client.name] = true
      names[#names + 1] = client.name
    end
  end
  if #names == 0 then
    return ""
  end
  return " " .. table.concat(names, ", ")
end

local function catppuccin_lualine_theme()
  local flavour = current_catppuccin_flavour()
  if not flavour then
    return "auto"
  end
  local ok, palettes = pcall(require, "catppuccin.palettes")
  if not ok then
    return "auto"
  end
  local ok_pal, c = pcall(palettes.get_palette, flavour)
  if not ok_pal or not c then
    return "auto"
  end
  local is_light = flavour == "latte"
  local pill_fg = is_light and c.base or c.crust
  local loc_bg = is_light and c.surface1 or c.surface1
  local loc_fg = is_light and c.text or c.lavender
  local function mode(accent)
    return {
      a = { bg = accent, fg = pill_fg, gui = "bold" },
      b = { bg = c.mantle, fg = c.text },
      c = { bg = c.mantle, fg = c.subtext1 },
      x = { bg = c.mantle, fg = c.subtext1 },
      y = { bg = c.mantle, fg = c.text },
      z = { bg = loc_bg, fg = loc_fg, gui = "bold" },
    }
  end
  return {
    normal = mode(is_light and c.blue or c.mauve),
    insert = mode(c.green),
    visual = mode(is_light and c.mauve or c.lavender),
    replace = mode(c.red),
    command = mode(c.peach),
    terminal = mode(c.teal),
    inactive = {
      a = { bg = c.mantle, fg = c.overlay0 },
      b = { bg = c.mantle, fg = c.overlay0 },
      c = { bg = c.mantle, fg = c.overlay0 },
    },
  }
end

local function catppuccin_bufferline_highlights()
  local ok, ctp_bl = pcall(require, "catppuccin.special.bufferline")
  local ok_p, palettes = pcall(require, "catppuccin.palettes")
  if not (ok and ok_p) then
    return nil
  end
  local m = palettes.get_palette("mocha")
  local l = palettes.get_palette("latte")
  return ctp_bl.get_theme({
    styles = { "bold" },
    custom = {
      mocha = {
        fill = { bg = m.crust },
        background = { fg = m.subtext0, bg = m.mantle },
        buffer_visible = { fg = m.subtext1, bg = m.mantle },
        buffer_selected = { fg = m.text, bg = m.base, style = { "bold" } },
        indicator_selected = { fg = m.mauve, bg = m.base },
        indicator_visible = { fg = m.overlay0, bg = m.mantle },
        modified = { fg = m.peach, bg = m.mantle },
        modified_visible = { fg = m.peach, bg = m.mantle },
        modified_selected = { fg = m.peach, bg = m.base },
        separator = { fg = m.crust, bg = m.mantle },
        separator_visible = { fg = m.crust, bg = m.mantle },
        separator_selected = { fg = m.crust, bg = m.base },
        offset_separator = { fg = m.surface1, bg = m.mantle },
      },
      latte = {
        fill = { bg = l.crust },
        background = { fg = l.subtext0, bg = l.mantle },
        buffer_visible = { fg = l.subtext1, bg = l.mantle },
        buffer_selected = { fg = l.text, bg = l.base, style = { "bold" } },
        indicator_selected = { fg = l.mauve, bg = l.base },
        indicator_visible = { fg = l.overlay0, bg = l.mantle },
        modified = { fg = l.peach, bg = l.mantle },
        modified_visible = { fg = l.peach, bg = l.mantle },
        modified_selected = { fg = l.peach, bg = l.base },
        separator = { fg = l.crust, bg = l.mantle },
        separator_visible = { fg = l.crust, bg = l.mantle },
        separator_selected = { fg = l.crust, bg = l.base },
        offset_separator = { fg = l.surface1, bg = l.mantle },
      },
    },
  })
end

local last_saved_mode = vim.o.background
local function save_theme_mode(mode)
  if (mode ~= "light" and mode ~= "dark") or mode == last_saved_mode then
    return
  end
  local path = vim.fn.stdpath("state") .. "/theme-mode"
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  if pcall(vim.fn.writefile, { mode }, path) then
    last_saved_mode = mode
  end
end

local function refresh_theme_chrome()
  if package.loaded["lualine"] then
    local ll = require("lualine")
    local cfg = ll.get_config()
    cfg.options.theme = catppuccin_lualine_theme()
    ll.setup(cfg)
  end
  if package.loaded["bufferline"] and current_catppuccin_flavour() then
    local bl_hl = catppuccin_bufferline_highlights()
    if bl_hl then
      local ok, bl = pcall(require, "bufferline")
      local ok_cfg, bl_cfg = pcall(require, "bufferline.config")
      if ok and ok_cfg then
        local cfg = vim.deepcopy(bl_cfg.get())
        cfg.highlights = bl_hl
        bl.setup(cfg)
      end
    end
  end
end

local theme_sync_group = vim.api.nvim_create_augroup("AppearanceThemeSync", { clear = true })
vim.api.nvim_create_autocmd("OptionSet", {
  group = theme_sync_group,
  pattern = "background",
  callback = function()
    local bg = vim.o.background
    save_theme_mode(bg)
    if (vim.g.colors_name or ""):find("catppuccin") then
      vim.schedule(function()
        local target = bg == "light" and "catppuccin-latte" or "catppuccin-mocha"
        if vim.g.colors_name ~= target then
          vim.cmd.colorscheme(target)
        else
          refresh_theme_chrome()
        end
      end)
    end
  end,
})
vim.api.nvim_create_autocmd("ColorScheme", {
  group = theme_sync_group,
  callback = function()
    if current_catppuccin_flavour() then
      save_theme_mode(vim.o.background)
    end
    vim.schedule(refresh_theme_chrome)
  end,
})

vim.api.nvim_create_user_command("ThemeToggle", function()
  local next_bg = vim.o.background == "dark" and "light" or "dark"
  vim.o.background = next_bg
  save_theme_mode(next_bg)
  vim.notify("主题已切换：" .. (next_bg == "light" and "柔和暖亮（Latte）" or "高对比暗色（Mocha）"), vim.log.levels.INFO)
end, { force = true })

return {
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-nvim" } },

  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "auto",
      background = {
        light = "latte",
        dark = "mocha",
      },
      term_colors = true,
      -- Soft warm-paper palette for Latte so bright ambient light stays comfortable and glare-free.
      color_overrides = {
        latte = {
          base = "#f5f2eb",
          mantle = "#ebe7de",
          crust = "#e0dbd0",
          surface0 = "#e2ddd2",
          surface1 = "#d2ccc0",
          surface2 = "#bab4a7",
          overlay0 = "#8c897f",
          overlay1 = "#737168",
          overlay2 = "#5e5d56",
          subtext0 = "#575866",
          subtext1 = "#474857",
          text = "#343647",
        },
      },
      styles = {
        comments = { "italic" },
        conditionals = { "italic", "bold" },
        keywords = { "bold" },
        functions = { "bold" },
        types = { "bold" },
        booleans = { "bold" },
      },
      lsp_styles = {
        virtual_text = {
          errors = { "italic" },
          hints = { "italic" },
          warnings = { "italic" },
          information = { "italic" },
        },
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
        inlay_hints = { background = true },
      },
      integrations = {
        blink_cmp = { style = "bordered" },
        diffview = true,
        dropbar = { enabled = true, color_mode = true },
        flash = true,
        gitsigns = true,
        grug_far = true,
        harpoon = true,
        lsp_trouble = true,
        mason = true,
        mini = { enabled = true },
        neotest = true,
        noice = true,
        render_markdown = true,
        snacks = { enabled = true, indent_scope_color = "mauve" },
        treesitter = true,
        which_key = true,
      },
      highlight_overrides = {
        all = function(c)
          return {
            WinBar = { fg = c.subtext1, bg = c.base },
            WinBarNC = { fg = c.overlay1, bg = c.base },

            -- Unified floating surfaces & crisp borders.
            NormalFloat = { fg = c.text, bg = c.mantle },
            FloatTitle = { fg = c.mauve, bg = c.mantle, bold = true },
            Pmenu = { fg = c.subtext1, bg = c.mantle },
            PmenuSel = { fg = c.text, bg = c.surface0, bold = true },
            PmenuMatch = { fg = c.mauve, bold = true },
            PmenuMatchSel = { fg = c.mauve, bg = c.surface0, bold = true },
            PmenuSbar = { bg = c.mantle },
            PmenuThumb = { bg = c.overlay0 },

            -- Completion & documentation popups (blink.cmp).
            BlinkCmpMenu = { fg = c.subtext1, bg = c.mantle },
            BlinkCmpMenuSelection = { fg = c.text, bg = c.surface0, bold = true },
            BlinkCmpLabel = { fg = c.text },
            BlinkCmpLabelMatch = { fg = c.mauve, bold = true },
            BlinkCmpLabelDescription = { fg = c.overlay2 },
            BlinkCmpLabelDetail = { fg = c.overlay2 },
            BlinkCmpDoc = { fg = c.text, bg = c.mantle },
            BlinkCmpDocSeparator = { fg = c.surface1, bg = c.mantle },
            BlinkCmpSignatureHelp = { fg = c.text, bg = c.mantle },

            -- Which-key legible palette.
            WhichKeyNormal = { bg = c.mantle },
            WhichKeyTitle = { fg = c.mauve, bg = c.mantle, bold = true },
            WhichKey = { fg = c.mauve, bold = true },
            WhichKeyGroup = { fg = c.blue, bold = true },
            WhichKeyDesc = { fg = c.text },
            WhichKeySeparator = { fg = c.overlay0 },
            WhichKeyValue = { fg = c.overlay2 },

            -- Noice cmdline & mini status messages.
            NoiceCmdlinePopup = { fg = c.text, bg = c.mantle },
            NoiceCmdlinePopupBorder = { fg = c.mauve, bg = c.mantle },
            NoiceCmdlinePopupTitle = { fg = c.mauve, bg = c.mantle, bold = true },
            NoiceCmdlinePopupBorderSearch = { fg = c.peach, bg = c.mantle },
            NoiceCmdlineIcon = { fg = c.mauve },
            NoiceCmdlineIconSearch = { fg = c.peach },
            NoiceConfirm = { fg = c.text, bg = c.mantle },
            NoiceMini = { fg = c.subtext1, bg = c.mantle },

            -- Snacks Picker, Explorer & Dropbar shared chrome.
            SnacksPicker = { fg = c.text, bg = c.mantle },
            SnacksPickerInput = { fg = c.text, bg = c.mantle },
            SnacksPickerPrompt = { fg = c.mauve, bold = true },
            SnacksPickerList = { fg = c.text, bg = c.mantle },
            SnacksPickerListCursorLine = { bg = c.surface0, bold = true },
            SnacksPickerPreview = { fg = c.text, bg = c.base },
            SnacksPickerMatch = { fg = c.mauve, bold = true },
            SnacksExplorerNormal = { bg = c.mantle },
            SnacksNotifierBorderWarn = { fg = c.yellow, bg = c.mantle },
            SnacksNotifierBorderError = { fg = c.red, bg = c.mantle },
            SnacksIndentScope = { fg = c.mauve },

            DropBarIconUISeparator = { fg = c.overlay0 },
            DropBarMenuNormalFloat = { fg = c.text, bg = c.mantle },
            YankyYanked = { link = "YankHighlight" },
          }
        end,
        mocha = function(c)
          return {
            -- High-legibility dark mode tuned for bright ambient room light.
            Comment = { fg = "#9399b2", style = { "italic" } },
            LineNr = { fg = "#9aa0ba" },
            LineNrAbove = { link = "LineNr" },
            LineNrBelow = { link = "LineNr" },
            CursorLine = { bg = "#2c2f44" },
            CursorLineNr = { fg = c.peach, bg = "#2c2f44", bold = true },
            Visual = { bg = "#3d4261", bold = false },
            MatchParen = { fg = c.peach, bg = "#424666", bold = true },
            LspInlayHint = { fg = "#a0a6c2", bg = "#272a3e", style = { "italic" } },
            WinSeparator = { fg = c.surface1 },
            VertSplit = { fg = c.surface1 },

            FloatBorder = { fg = c.overlay0, bg = c.mantle },
            PmenuBorder = { fg = c.overlay0, bg = c.mantle },
            BlinkCmpMenuBorder = { fg = c.overlay0, bg = c.mantle },
            BlinkCmpDocBorder = { fg = c.overlay0, bg = c.mantle },
            BlinkCmpSignatureHelpBorder = { fg = c.overlay0, bg = c.mantle },
            WhichKeyBorder = { fg = c.overlay0, bg = c.mantle },
            NoiceConfirmBorder = { fg = c.overlay0, bg = c.mantle },
            DropBarMenuFloatBorder = { fg = c.overlay0, bg = c.mantle },

            SnacksPickerBorder = { fg = c.overlay0, bg = c.mantle },
            SnacksPickerInputBorder = { fg = c.overlay0, bg = c.mantle },
            SnacksPickerListBorder = { fg = c.overlay0, bg = c.mantle },
            SnacksPickerPreviewBorder = { fg = c.overlay0, bg = c.base },
            SnacksPickerTitle = { fg = c.crust, bg = c.mauve, bold = true },
            SnacksPickerInputTitle = { fg = c.crust, bg = c.blue, bold = true },
            SnacksPickerListTitle = { fg = c.crust, bg = c.lavender, bold = true },
            SnacksPickerPreviewTitle = { fg = c.crust, bg = c.teal, bold = true },
            SnacksNotifierBorderInfo = { fg = c.overlay0, bg = c.mantle },
            SnacksNotifierBorderDebug = { fg = c.overlay0, bg = c.mantle },
            SnacksNotifierBorderTrace = { fg = c.overlay0, bg = c.mantle },
            SnacksIndent = { fg = "#3b3e57" },

            LspReferenceText = { bg = "#373a54" },
            LspReferenceRead = { bg = "#373a54" },
            LspReferenceWrite = { bg = "#473b5e", underline = true },
            YankHighlight = { bg = "#504673", fg = c.text, bold = true },
            YankyPut = { bg = "#354d54", fg = c.text },
          }
        end,
        latte = function(c)
          return {
            -- Warm paper light mode: comfortable contrast, vibrant jewel syntax, crisp line numbers.
            Comment = { fg = "#767782", style = { "italic" } },
            LineNr = { fg = "#78776f" },
            LineNrAbove = { link = "LineNr" },
            LineNrBelow = { link = "LineNr" },
            CursorLine = { bg = "#ebe6da" },
            CursorLineNr = { fg = "#d95f02", bg = "#ebe6da", bold = true },
            Visual = { bg = "#d6daf0", bold = false },
            MatchParen = { fg = "#d95f02", bg = "#ddd7c9", bold = true },
            LspInlayHint = { fg = "#6d6f7c", bg = "#e7e2d6", style = { "italic" } },
            WinSeparator = { fg = c.surface1 },
            VertSplit = { fg = c.surface1 },

            FloatBorder = { fg = "#b2aca0", bg = c.mantle },
            PmenuBorder = { fg = "#b2aca0", bg = c.mantle },
            BlinkCmpMenuBorder = { fg = "#b2aca0", bg = c.mantle },
            BlinkCmpDocBorder = { fg = "#b2aca0", bg = c.mantle },
            BlinkCmpSignatureHelpBorder = { fg = "#b2aca0", bg = c.mantle },
            WhichKeyBorder = { fg = "#b2aca0", bg = c.mantle },
            NoiceConfirmBorder = { fg = "#b2aca0", bg = c.mantle },
            DropBarMenuFloatBorder = { fg = "#b2aca0", bg = c.mantle },

            SnacksPickerBorder = { fg = "#b2aca0", bg = c.mantle },
            SnacksPickerInputBorder = { fg = "#b2aca0", bg = c.mantle },
            SnacksPickerListBorder = { fg = "#b2aca0", bg = c.mantle },
            SnacksPickerPreviewBorder = { fg = "#b2aca0", bg = c.base },
            SnacksPickerTitle = { fg = c.base, bg = c.mauve, bold = true },
            SnacksPickerInputTitle = { fg = c.base, bg = c.blue, bold = true },
            SnacksPickerListTitle = { fg = c.base, bg = c.lavender, bold = true },
            SnacksPickerPreviewTitle = { fg = c.base, bg = c.teal, bold = true },
            SnacksNotifierBorderInfo = { fg = "#b2aca0", bg = c.mantle },
            SnacksNotifierBorderDebug = { fg = "#b2aca0", bg = c.mantle },
            SnacksNotifierBorderTrace = { fg = "#b2aca0", bg = c.mantle },
            SnacksIndent = { fg = "#dbd5c8" },

            LspReferenceText = { bg = "#dfdcf0" },
            LspReferenceRead = { bg = "#dfdcf0" },
            LspReferenceWrite = { bg = "#e8d5ee", underline = true },
            YankHighlight = { bg = "#d7c8f5", fg = c.text, bold = true },
            YankyPut = { bg = "#c5e5e2", fg = c.text },
          }
        end,
      },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local icons = LazyVim.config.icons
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        theme = catppuccin_lualine_theme(),
        globalstatus = true,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
      })
      opts.sections = {
        lualine_a = {
          {
            "mode",
            icon = "",
            separator = { left = "", right = "" },
            padding = { left = 1, right = 1 },
          },
        },
        lualine_b = {
          {
            "branch",
            icon = "",
            color = function()
              return { fg = Snacks.util.color("Statement"), gui = "bold" }
            end,
            padding = { left = 2, right = 1 },
          },
          {
            "diff",
            symbols = {
              added = icons.git.added,
              modified = icons.git.modified,
              removed = icons.git.removed,
            },
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end
            end,
            padding = { left = 1, right = 1 },
          },
        },
        lualine_c = {
          {
            "filetype",
            icon_only = true,
            separator = "",
            padding = { left = 1, right = 0 },
          },
          {
            LazyVim.lualine.pretty_path({ length = 3 }),
            padding = { left = 0, right = 1 },
          },
          {
            "diagnostics",
            symbols = {
              error = icons.diagnostics.Error,
              warn = icons.diagnostics.Warn,
              info = icons.diagnostics.Info,
              hint = icons.diagnostics.Hint,
            },
            padding = { left = 1, right = 1 },
          },
        },
        lualine_x = {
          Snacks.profiler.status(),
          {
            function()
              return require("noice").api.status.command.get()
            end,
            cond = function()
              return package.loaded["noice"] and require("noice").api.status.command.has()
            end,
            color = function()
              return { fg = Snacks.util.color("Statement") }
            end,
          },
          {
            function()
              return require("noice").api.status.mode.get()
            end,
            cond = function()
              return package.loaded["noice"] and require("noice").api.status.mode.has()
            end,
            color = function()
              return { fg = Snacks.util.color("Constant") }
            end,
          },
          {
            function()
              return " " .. require("dap").status()
            end,
            cond = function()
              return package.loaded["dap"] and require("dap").status() ~= ""
            end,
            color = function()
              return { fg = Snacks.util.color("Debug") }
            end,
          },
          {
            require("lazy.status").updates,
            cond = require("lazy.status").has_updates,
            color = function()
              return { fg = Snacks.util.color("Special") }
            end,
          },
          {
            lsp_client_names,
            color = function()
              return { fg = Snacks.util.color("Function") }
            end,
            padding = { left = 1, right = 1 },
          },
        },
        lualine_y = {
          { "progress", padding = { left = 1, right = 1 } },
        },
        lualine_z = {
          {
            "location",
            icon = "",
            separator = { left = "", right = "" },
            padding = { left = 1, right = 1 },
          },
        },
      }
      return opts
    end,
  },

  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      local diag_icons = LazyVim.config.icons.diagnostics
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        max_name_length = 24,
        truncate_names = true,
        tab_size = 20,
        show_buffer_icons = true,
        colored_icons = true,
        separator_style = { "", "" },
        indicator = { icon = "▎", style = "icon" },
        modified_icon = "●",
        left_trunc_marker = "",
        right_trunc_marker = "",
        diagnostics_indicator = function(_, _, diag)
          local parts = {}
          if diag.error then
            parts[#parts + 1] = diag_icons.Error .. diag.error
          end
          if diag.warning then
            parts[#parts + 1] = diag_icons.Warn .. diag.warning
          end
          return table.concat(parts, " ")
        end,
        offsets = {
          {
            filetype = "snacks_layout_box",
            text = "󰙅  Explorer",
            highlight = "FloatTitle",
            text_align = "left",
            separator = true,
          },
        },
      })
      if current_catppuccin_flavour() then
        local bl_hl = catppuccin_bufferline_highlights()
        if bl_hl then
          opts.highlights = bl_hl
        end
      end
      return opts
    end,
  },

  {
    "Bekaboo/dropbar.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      icons = {
        enable = true,
        ui = {
          bar = {
            separator = "  ",
            extends = "…",
          },
        },
      },
      bar = {
        enable = function(buf, win)
          return vim.g.visual_dropbar ~= false
            and code(buf, win)
            and vim.api.nvim_buf_get_name(buf) ~= ""
            and (vim.wo[win].winbar == "" or vim.wo[win].winbar:find("v:lua.dropbar", 1, true) ~= nil)
        end,
        update_debounce = 60,
        hover = false,
        truncate = true,
      },
      menu = {
        win_configs = {
          border = "rounded",
        },
      },
      sources = {
        path = {
          max_depth = 3,
          unique = false,
          relative_to = function()
            return vim.fn.getcwd()
          end,
        },
      },
    },
    keys = {
      { "<leader>cB", function() require("dropbar.api").pick() end, desc = "Pick breadcrumb / symbol" },
      { "<leader>uB", dropbar_toggle, desc = "Toggle breadcrumbs" },
    },
  },

  {
    "folke/noice.nvim",
    opts = {
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        lsp_doc_border = true,
      },
      views = {
        cmdline_popup = {
          border = {
            style = "rounded",
            padding = { 0, 1 },
          },
          win_options = {
            winhighlight = {
              Normal = "NoiceCmdlinePopup",
              FloatBorder = "NoiceCmdlinePopupBorder",
              FloatTitle = "NoiceCmdlinePopupTitle",
            },
          },
        },
        popupmenu = {
          border = {
            style = "rounded",
            padding = { 0, 1 },
          },
          win_options = {
            winhighlight = {
              Normal = "NormalFloat",
              FloatBorder = "FloatBorder",
            },
          },
        },
        mini = {
          win_options = {
            winblend = 0,
          },
        },
      },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      preset = "helix",
      win = {
        border = "rounded",
        padding = { 1, 2 },
        title = true,
        title_pos = "center",
      },
    },
  },

  {
    "folke/snacks.nvim",
    opts = {
      animate = { enabled = true },
      notifier = {
        enabled = true,
        style = "compact",
        top_down = true,
        margin = { top = 1, right = 1, bottom = 0 },
      },
      styles = {
        float = { border = "rounded" },
        input = { border = "rounded" },
        notification = {
          border = "rounded",
          wo = { wrap = true },
        },
      },
      scroll = {
        enabled = true,
        animate = { duration = { step = 10, total = 150 }, easing = "outCubic" },
        animate_repeat = { delay = 100, duration = { step = 5, total = 45 }, easing = "outQuad" },
        filter = function(buf)
          return vim.g.snacks_scroll ~= false and vim.b[buf].snacks_scroll ~= false and code(buf)
        end,
      },
      indent = {
        enabled = true,
        animate = {
          enabled = true,
          style = "out",
          easing = "outQuad",
          duration = { step = 16, total = 140 },
        },
        indent = { char = "▏", hl = "SnacksIndent" },
        scope = { enabled = true, char = "▏", hl = "SnacksIndentScope", underline = false, only_current = true },
        chunk = { enabled = false },
        filter = function(buf, win)
          return vim.g.snacks_indent ~= false and vim.b[buf].snacks_indent ~= false and scope_code(buf, win)
        end,
      },
      words = {
        enabled = true,
        debounce = 220,
        modes = { "n" },
        notify_end = false,
        filter = function(buf)
          return vim.g.snacks_words ~= false and vim.b[buf].snacks_words ~= false and code(buf)
        end,
      },
      dim = {
        enabled = false,
        animate = { enabled = true, duration = { step = 8, total = 110 }, easing = "outQuad" },
        filter = function(buf)
          return vim.g.snacks_dim ~= false and vim.b[buf].snacks_dim ~= false and scope_code(buf)
        end,
      },
      zen = {
        toggles = { dim = false, git_signs = false },
        win = { width = 110 },
      },
    },
    keys = {
      {
        "<leader>uW",
        function()
          if Snacks.words.enabled then
            Snacks.words.disable()
            vim.notify("符号引用高亮：已关闭", vim.log.levels.INFO)
          else
            Snacks.words.enable()
            vim.notify("符号引用高亮：已开启", vim.log.levels.INFO)
          end
        end,
        desc = "Toggle symbol highlights",
      },
    },
  },

  {
    "sphamba/smear-cursor.nvim",
    opts = {
      enabled = false,
      cursor_color = "none",
      hide_target_hack = false,
      smear_between_buffers = false,
      smear_between_neighbor_lines = false,
      smear_insert_mode = false,
      smear_replace_mode = false,
      smear_terminal_mode = false,
      smear_to_cmd = false,
      stiffness = 0.85,
      trailing_stiffness = 0.65,
      damping = 0.92,
      distance_stop_animating = 0.5,
      max_length = 8,
      time_interval = 17,
      particles_enabled = false,
      filetypes_disabled = {
        "snacks_terminal",
        "snacks_picker_list",
        "snacks_picker_input",
        "snacks_dashboard",
        "help",
        "lazy",
        "mason",
        "Trouble",
        "grug-far",
      },
    },
    config = function(_, opts)
      require("smear_cursor").setup(opts)
      local group = vim.api.nvim_create_augroup("VisualSmearEligibility", { clear = true })
      vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "TermEnter", "FileType" }, {
        group = group,
        callback = function()
          smear_sync()
          vim.schedule(smear_sync)
        end,
      })
      smear_sync()
      vim.schedule(smear_sync)
      vim.api.nvim_create_user_command("SmearCursorToggle", function()
        vim.g.visual_smear = vim.g.visual_smear ~= true
        smear_sync()
        vim.notify("光标拖尾：" .. (vim.g.visual_smear and "已开启" or "已关闭"), vim.log.levels.INFO)
      end, { force = true })
    end,
    keys = {
      { "<leader>uM", function() vim.cmd.SmearCursorToggle() end, desc = "Toggle cursor trail" },
    },
  },
}
