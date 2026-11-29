return {
  {
    "ThePrimeagen/harpoon", dependencies={"nvim-lua/plenary.nvim"},
    opts=function(_,opts)
      opts.settings=vim.tbl_extend("force",opts.settings or {},{
        key=function() return "lazyvim-project-files" end, save_on_toggle=true, sync_on_ui_close=true,
      })
      local select=require('harpoon.config').get_default_config().default.select
      opts.default=vim.tbl_extend("force",opts.default or {},{
        get_root_dir=function() return vim.fn.getcwd() end,
        select=function(item,list,options)
          if not item then return end
          local path=vim.fs.joinpath(vim.fn.getcwd(),item.value)
          local buf=vim.fn.bufnr(path)
          if vim.fn.filereadable(path)==0 and not (buf>=0 and vim.api.nvim_buf_is_loaded(buf)) then
            return vim.notify('Harpoon 文件已移动或删除：'..item.value..'；请在菜单删除旧条目后重新标记',vim.log.levels.WARN)
          end
          return select(item,list,options)
        end,
      })
    end,
    keys=function()
      local keys={
      {"<leader>H",function()
        if vim.bo.buftype~='' or vim.b.productivity_special or vim.fn.filereadable(vim.api.nvim_buf_get_name(0))==0 then
          return vim.notify('Harpoon 仅标记已保存的代码文件',vim.log.levels.INFO)
        end
        local h=require('harpoon');h:list(vim.fn.getcwd()):add();h:sync()
      end,desc="Harpoon: add current file"},
      {"<leader>h",function()
        local h=require('harpoon');h.ui:toggle_quick_menu(h:list(vim.fn.getcwd()),{ui_max_width=72,border='rounded'})
      end,desc="Harpoon: marked files"},
      }
      for i=1,9 do
        keys[#keys+1]={"<leader>"..i,function() require('harpoon'):list(vim.fn.getcwd()):select(i) end,desc="Harpoon project file "..i}
      end
      return keys
    end,
  },
}
