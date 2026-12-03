local M={}
function M.scratch_toggle()
  if vim.b.productivity_scratch then
    pcall(vim.cmd.close)
  else Snacks.scratch({ft='markdown'}) end
end
function M.scratch_new()
  vim.ui.select({'markdown','sql','json','python','go','lua','typescript'},{prompt='Scratch 文件类型'},function(ft)
    if not ft then return end
    vim.ui.input({prompt='Scratch 名称: ',default='Notes '..os.date('%Y%m%d-%H%M%S')},function(name)
      if name and name~='' then Snacks.scratch({name=name,ft=ft}) end
    end)
  end)
end
function M.scratch_list()
  local cwd=vim.fs.normalize(vim.fn.getcwd())
  Snacks.picker.scratch({transform=function(item)
    return item.item ~= nil and item.item.cwd==cwd
  end})
end
function M.switch_project(picker,item,action)
  if picker then picker:close() end
  if not item then return end
  local dir=item.file
  if vim.fn.isdirectory(dir)~=1 then return vim.notify('项目目录不存在：'..dir,vim.log.levels.WARN) end
  for _,p in ipairs(Snacks.picker.get({source='explorer'})) do p:close() end
  -- Global cwd also keeps Snacks Scratch and Harpoon keyed to the same directory.
  -- This never sends `cd` to an existing shell and never loads a session.
  vim.cmd.cd(vim.fn.fnameescape(dir))
  if action == "cwd" then return end
  if action == "explorer" then return Snacks.explorer({cwd=dir,follow_file=false}) end
  if action == "grep" then return Snacks.picker.grep({cwd=dir}) end
  if action == "recent" then return Snacks.picker.recent({cwd=dir,filter={cwd=true}}) end
  Snacks.picker.files({cwd=dir})
end
return M
