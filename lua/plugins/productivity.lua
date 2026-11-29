local dev={}
for _,p in ipairs({'~/linknlatch-project','~/projects','~/dev','~/work','~/src'}) do
  p=vim.fn.expand(p)
  if vim.fn.isdirectory(p)==1 then dev[#dev+1]=p end
end
return {
  {"folke/snacks.nvim",opts={
    scratch={
      ft='markdown',autowrite=true,filekey={cwd=true,branch=false,count=true},
      win={width=0.8,height=0.7,border='rounded',keys={q='hide'},on_buf=function(win)
        vim.b[win.buf].productivity_scratch=true
        vim.b[win.buf].productivity_special=true
        vim.b[win.buf].autoformat=false
      end},
      win_by_ft={lua={keys={source=false}}},
    },
    picker={sources={
      projects={dev=dev,max_depth=3,recent=true,
        patterns={'.git','go.mod','go.work','package.json','pyproject.toml','Cargo.toml','Makefile'},
        win={input={keys={
          ['<c-e>']={function(p,i) require('workspace.productivity').switch_project(p,i,'explorer') end,mode={'n','i'}},
          ['<c-f>']={function(p,i) require('workspace.productivity').switch_project(p,i) end,mode={'n','i'}},
          ['<c-g>']={function(p,i) require('workspace.productivity').switch_project(p,i,'grep') end,mode={'n','i'}},
          ['<c-r>']={function(p,i) require('workspace.productivity').switch_project(p,i,'recent') end,mode={'n','i'}},
          ['<c-w>']={function(p,i) require('workspace.productivity').switch_project(p,i,'cwd') end,mode={'n','i'}},
          ['<c-t>']=false,
        }}},
        confirm=function(p,item) require('workspace.productivity').switch_project(p,item) end,
      },
      scratch={win={input={keys={['<c-x>']=false,['<c-n>']={function(p) p:close();require('workspace.productivity').scratch_new() end,mode={'n','i'},desc='New named Scratch'}}}}}, -- no accidental scratch deletion
    }},
  }},
}
