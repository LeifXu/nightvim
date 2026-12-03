# LazyVim 键盘工作区

`Space` 是 Leader。以下 Space 组合键均在 Normal 模式使用。

## 启动与文件

`nvim .` 默认只有编辑区，优先打开 README.md、main.go、go.mod、package.json 或 pyproject.toml；没有这些文件时打开目录中的第一个普通文件。空目录保留一个可编辑空 Buffer。不会自动打开树、Shell 或 Codex。

| 快捷键 | 功能 |
|---|---|
| `Space e` | 显示／隐藏 Snacks 文件树 |
| `Space Space` | 搜索项目文件 |
| `Space sg` | 搜索项目文本 |
| `Space ,` | 查找已打开的文件 Buffer |
| `Space fr` | 最近文件 |
| `Shift h` / `Shift l` | 前一个／后一个 Buffer |
| `Space bb` | 切回上一个文件 |
| `Space bd` | 关闭文件 Buffer，保留窗口布局；终端中则隐藏终端 |
| `Space bo` | 关闭其他文件 Buffer；不关闭终端；未保存内容保留确认 |
| `jk` | 插入模式返回 Normal；不作用于 Terminal 输入模式 |

文件树最多 30 列，窄屏不超过三分之一。`h/l` 折叠／打开，`a` 新建，`r` 重命名，`c` 复制，`m` 移动，`d` 删除（确认后永久删除），`y/p` 复制路径／粘贴文件，`H` 切换隐藏文件，`I` 切换忽略文件，`?` 查看帮助。隐藏文件默认可见，node_modules、.git、.venv、dist 默认过滤。重命名沿用 Snacks 的 Buffer/LSP 通知。

## 窗口与对照

| 快捷键 | 功能 |
|---|---|
| `Ctrl h/j/k/l` | Normal 模式切换左／下／上／右窗口 |
| `Space wv` / `Space ws` | 垂直／水平分屏；可以在两窗打开同一文件 |
| `Space wc` | 关闭窗口；终端窗口则隐藏，保留进程 |
| `Space wo` | 只保留当前窗口，其他 Buffer／终端进程继续存在 |
| `Space wm` | 最大化当前窗口／恢复尺寸；不关闭其他窗口 |
| `Space w+` / `Space w-` | 增高／降低 3 行 |
| `Space w>` / `Space w<` | 增宽／缩窄 5 列 |
| `Space w=` | 均分窗口尺寸 |
| `Ctrl 方向键` | LazyVim 原生调整尺寸；终端输入中不拦截 |
| `Space wD` | 当前窗口启用 Diff；需要比较的两个窗口各按一次 |
| `Space wd` | 退出全部窗口的 Diff |

顶部是文件 Buffer 标签，不是窗口或 Tabpage。先 `Space wv`，再 `Space ,` 选择另一个文件即可左右对照。`Space wm` 用于尺寸恢复；若要新增、关闭、移动窗口，建议先恢复尺寸。

## 多 fish 终端

| 快捷键 | 功能 |
|---|---|
| `Space tt` / `Alt t` | 显示／隐藏当前或最近终端；没有则创建 |
| `Space tn` | 新建独立 fish Shell（仅此键明确创建新会话） |
| `Space tl` | 按编号、名称、目录、运行状态选择已有终端 |
| `Space tv` | 当前／最近终端移到右侧，约 40% 宽；没有则创建 |
| `Space th` | 当前／最近终端移到底部，约 25% 高，最多 15 行 |
| `Space tr` | 重命名终端；名称不会执行任何程序 |
| `Space tq` | 隐藏终端，保留运行进程 |
| `Space tX` | 确认后终止该终端进程并关闭；取消为默认选项 |
| `Space ft` / `Space fT` | 同一终端管理器的开关／选择入口 |
| `F8`（Terminal 输入） | 退出终端输入，焦点回到代码窗口 |
| `F8`（Normal） | 焦点回到最近终端并进入输入；没有则创建 |
| `Ctrl-\` 然后 `Ctrl-n` | 原生方式退出 Terminal 输入，留在终端 Normal 模式 |
| `i`（终端 Normal） | 重新输入终端命令 |
| `Alt p`（Terminal 输入） | 将 Windows 剪贴板文本发送到终端 |

同一位置只显示一个终端，切换时隐藏旧窗口；一个底部 Shell 和一个右侧 Shell 可以同时显示。编号 Shell／Codex／Tests 只是名称。Shell 的目录在创建时取当前项目目录，已有 Shell 的目录不会被切换或重置。隐藏和移动不结束任务；退出整个 Neovim 不提供会话持久化。

Terminal 输入中 Esc、Ctrl+C、方向键、Enter、Ctrl+h/j/k/l 原样交给 fish/Codex。想切窗口时先 F8 回编辑器，再用 Ctrl+h/j/k/l；想查看终端历史输出则用原生 Ctrl-\ Ctrl-n，随后 `gg/G`、`Ctrl u/d`、`/` 搜索、`n/N` 查找。选择输出后 `Space y` 复制到 Windows 剪贴板；输入模式 `Alt p` 粘贴。Shell 普通粘贴含换行的内容可能执行命令，粘贴前检查内容。

### 手动启动 Codex

打开 Shell 后自行输入 `codex`、`codex-google` 或 `codex-qq`。后两者是已有的 fish function，继续使用其原有 CODEX_HOME；不需要创建包装脚本。

例如：`Space tn` 新建第二个 Shell → `Space tv` 移到右侧 → 手动输入 `codex-google`。用 F8 返回代码。需要测试终端时 `Space tn`，再手动运行 `go test ./...`。

Sidekick 已从活动配置禁用，不再提供 `Space aa/as/af/av/at/ap`、`Ctrl .` 等 AI 快捷键，也不再自动传递文件、选区或诊断上下文。普通终端不具备同等上下文能力，需自行复制粘贴。

## 诊断、函数与剪贴板

| 快捷键 | 功能 |
|---|---|
| `K` / `gK` | 函数文档／参数签名 |
| `gd` / `gr` / `Space cr` | 定义／引用／重命名 |
| `Space cd` / `Space xx` | 行诊断／诊断列表 |
| `]d` / `[d` | 下一处／上一处诊断 |
| `Space cf` / `Space uf` | 格式化／切换保存时格式化 |
| `Space y` / `Space p` | 复制到 Windows 剪贴板／从 Windows 剪贴板粘贴 |
| `d` / `D` / `x` / `X` / `Delete` / `c` / `C` | 编辑时保留已复制的内容。用 `"add` 剪切一行到寄存器 `a`，再用 `"ap` 粘贴 |

Windows Terminal 对 Alt 和功能键的实际传递需人工验证；不便时终端管理键都可在原生 Ctrl-\ Ctrl-n 后使用。配置备份位于 `~/.local/state/nvim/config-backups/workspace-20261122-232835/`。更改配置后请重启 Neovim；先自行退出或安排好现有终端中的任务，勿直接在运行任务的旧会话中强制重载。

## 无 F 区键盘：推荐终端操作

- **Alt+o**：终端与代码间切换焦点，终端窗口保持显示；F8 仍可用。
- **Alt+k / Alt+j**（终端输入模式）：底部终端增高／降低 3 行，可连续按。
- **Alt+l / Alt+h**（终端输入模式）：右侧终端增宽／缩窄 5 列。
- **Space t+ / Space t-**（Normal）：直接调整最近终端的尺寸，无需先切到终端窗口。底部调高度，右侧调宽度。
- **Space to**（Normal）：进入最近终端输入。不便使用 Alt 时，原生 Ctrl-\ Ctrl-n 退出终端输入，再 Ctrl+w p 回编辑器。

这些调整记住每个终端的高度／宽度，隐藏后再打开、底部与右侧来回移动仍保留（当前 Neovim 会话内）。Alt+j/k 在代码 Normal 模式仍保留原有的移动代码行操作。Windows Terminal 的 Alt 键传递仍需实际确认。

## 当前目录范围与诊断修复

文件树、文件／全文搜索、最近文件、Buffer 列表和顶部文件标签均限定在 `:pwd` 所示目录及其子目录。进入子项目启动 `nvim .` 不会再自动扩展到父级 Git 仓库；目录外的已打开文件只是隐藏，不会删除或丢失修改。可用 `:cd 路径` 主动改变工作目录。

错误行持续显示行尾诊断，光标所在行仍可展开完整诊断。`Space ce` 重新启用行内诊断；`Space cd` 查看当前行诊断浮窗，`Space xx` 查看诊断列表。语言服务需成功附加才能发现类型错误；运行时异常需执行程序或调试才能发现。

## 视觉与符号导航

| 快捷键 | 功能 |
|---|---|
| Space uz | 专注模式／恢复，保留底层终端进程 |
| Space uD | Dim 代码聚焦，默认关闭 |
| Space uS | 平滑滚动开关 |
| Space ug | 缩进线开关 |
| Space uW | LSP 符号引用高亮开关 |
| Space uM | 光标拖尾开关 |
| Space uB | 顶部路径与符号面包屑开关 |
| Space cB | 键盘选择面包屑中的路径／符号 |
| Space uY | 原生复制高亮开关 |
| Space sr | Grug-far 项目搜索替换，预览后手动执行 |

以上在 Normal 模式使用，大小写敏感。终端不启用拖尾、平滑滚动、缩进线或 dropbar；Alt+o、Alt+j/k/h/l、F8 及多终端键位不变。参数、版本与验收说明见 VISUAL-ENHANCEMENTS.md。

## Git 审查、标记、草稿与项目

| 快捷键 | 功能 |
|---|---|
| Space gV | 工作区 Git 差异（Diffview） |
| Space gF / Space gH | 当前文件历史／仓库历史 |
| q（Diffview 内） | 退出审查并返回原布局 |
| Tab / Shift+Tab（Diffview 内） | 下一／上一个变更文件 |
| Space H | 将当前文件加入项目 Harpoon |
| Space h | 编辑当前项目标记列表；dd 删除、dd+p 调序、q 保存退出 |
| Space 1～9 | 当前项目第 1～9 个标记文件 |
| Space . | 默认 Markdown Scratch 开关 |
| Space S | 当前项目 Scratch 列表 |
| Space fN | 新建有名称和语言类型的 Scratch |
| Space fp | 项目选择；只切目录，不加载会话 |

Space gh 原有 Git 修改块前缀保留。以上不会替代 Bufferline 或多终端管理。项目切换不改变已有 Shell 的工作目录，也不结束进程；新终端使用新项目目录。

新建终端使用 Neovim 专用 Starship 配置，避免原提示符中的 U+200B 显示为 <200b>。既有任务不重启。详细用法、测试、版本与回滚见 PRODUCTIVITY.md。

## 注释标签与 Go 调试（2026-11-24）

已启用 mini.surround、DAP、Go 适配器和 Delve；Neotest 未启用。

- `// TODO:` 待办；`// HACK:` 临时方案；`// ERROR:` 错误风险；`// BUG:` 已知缺陷。支持对应小写标签，要求英文冒号。
- `Space st` 搜索全部标签；`Space sE` 搜索 ERROR／BUG／FIX 类别；`]t`／`[t` 跳转标签。
- `gsaiw"` 给单词加双引号；`gsd"` 删除双引号；`gsr"'` 双引号换单引号。
- `Space db` 断点；`Space dc` 开始／继续；`Space di` 单步进入；`Space dO` 单步越过；`Space do` 跳出；`Space du` 面板；`Space dt` 结束。

标签配置：`lua/plugins/comment-tags.lua`。详细手册：`/mnt/f/Documents/tmp-doc/CodeDoc/Neovim 配置快捷键汇总.md`。

## Yanky 复制历史

- `Space sy` 搜索历史，Enter 粘贴；列表内 Ctrl+y 放入 Vim 寄存器，Ctrl+x 删除历史项。
- 普通 p/P 粘贴后，`[y` 换成更早的历史，`]y` 切回较新的历史。
- Space p/y 继续用于 Windows 剪贴板；关闭系统剪贴板自动同步和编号寄存器同步。
- 原生复制高亮仍由 Space uY 控制，Yanky 提供粘贴高亮。
- `:YankyClearHistory` 清空历史；默认最多 100 条，使用 ShaDa 存储。
