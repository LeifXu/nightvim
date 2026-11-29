# Git 审查、快速文件、Scratch 与项目切换

保留原有 Explorer、Bufferline、多窗口、编号式 fish Shell、视觉开关和手动 Codex 工作流。仅新增 Diffview 与 Harpoon2；没有全量升级已有插件，没有新增终端或会话管理器。

## 快捷键

Normal 模式依次输入，大小写敏感。Space gh 原有 Git 修改块前缀保留。

| 按键 | 功能 |
|---|---|
| Space gV | 打开当前工作区 Diffview |
| Space gF | 当前文件 Git 历史 |
| Space gH | 仓库历史 |
| q（Diffview 内） | 关闭审查 Tabpage，返回原编辑布局 |
| Tab / Shift+Tab（Diffview 内） | 下一／上一个变更文件 |
| Enter / l（Diffview 文件列表） | 打开选中文件或历史项 |
| Ctrl h/j/k/l | 仍为窗口切换 |
| Space H | 将当前已保存文件加入当前项目 Harpoon |
| Space h | 打开当前项目 Harpoon 列表 |
| Space 1～9 | 跳转到当前项目第 1～9 个标记 |
| Space . | 打开默认 Markdown Scratch；在 Scratch 内则关闭浮窗并保存内容 |
| Space S | 选择当前项目已有 Scratch |
| Space fN | 选择语言、输入名称，新建独立 Scratch |
| Ctrl+n（Scratch 列表中） | 新建有名称和语言类型的 Scratch |
| q（Scratch Normal 模式） | 隐藏并保留内容 |
| Space fp | 模糊搜索并切换项目 |

## Diffview：审查 Codex 的磁盘改动

在 Shell 中自行运行 Codex，回编辑器后按 Space gV。Diffview 使用独立 Tabpage，左侧文件列表 30 列，右侧左右对比；原编辑 Tabpage 的 Explorer 和终端布局保留。

命令：`:DiffviewOpen`、`:DiffviewClose`、`:DiffviewFileHistory`、`:DiffviewFileHistory %`。比较提交可用 `:DiffviewOpen HEAD~1..HEAD` 或指定两个提交的范围（需存在对应提交）。有冲突的仓库用 `:DiffviewOpen` 查看三栏布局；解决冲突需要你明确编辑或使用原生 diffget，再自行决定保存和暂存。

这是“审查优先”，不是强制只读。工作区一侧仍可以手动编辑。没有绑定暂存、恢复、reset 或一键选择冲突版本的操作，也不会自动提交。q 只退出视图，不恢复磁盘文件。需要写入改动时仍由你明确保存。原有 Gitsigns 的 Git 操作键位继续存在。

## Harpoon2：常编辑的几份文件

逐个打开文件按 Space H，再用 Space 1～4 直接跳转。Space h 列表是可编辑的路径列表：dd 删除一项，dd 后 p/P 移动行调整顺序，q/Esc 保存列表并关闭，Enter 打开选中项。

标记采用当前工作目录命名的官方 Harpoon 列表，存放于插件的用户数据中；不同项目隔离，重复添加不会重复。使用统一存储 key，确保从其他目录启动后切换项目，也能恢复已保存的项目列表。终端和 Scratch 不加入标记。文件已移动／删除会提示；旧 Buffer 仍已加载时允许查看，避免丢失编辑内容。可删除旧标记后重新添加新路径。

## Scratch：临时 SQL、笔记和代码

Space . 是按当前项目划分的默认 Markdown 草稿。Space fN 可创建 SQL、JSON、Python、Go、Lua、TypeScript 等不同名称的草稿；Space S 只显示当前项目的记录。同名同语言同项目会恢复原草稿；使用不同名称创建多个。

采用 Snacks 官方存储 `~/.local/share/nvim/scratch/` 和 metadata。只对 Scratch 启用隐藏时保存，禁用其自动格式化，正式项目保存逻辑不变。Lua Scratch 的 Enter 执行映射已关闭；不会自动运行草稿代码。列表中 Ctrl+x 删除键已取消，旧 Scratch 没有清理。查看所有项目的旧草稿可显式执行 `:lua Snacks.scratch.select()`。

浮窗支持普通编辑、Space y/p 访问 Windows 剪贴板；拖尾、滚动、Dim、引用高亮和 dropbar 在这些特殊窗口中排除。

## Projects：切项目不动旧 Shell

Space fp 会发现最近项目，并从实际存在的 `~/linknlatch-project/` 等开发目录扫描，深度最多 3 层。使用 .git、go.mod、go.work、package.json、pyproject.toml、Cargo.toml、Makefile 等标记。当前实际配置只加入检测到存在的目录。

Enter：切换编辑器 cwd 并打开目标项目文件选择器。不会加载 persistence/session，也不会自动恢复终端。旧项目的已打开文件和未保存内容仍保留；顶部标签和文件列表按新 cwd 过滤。

项目选择器内 Ctrl+e：切目录并打开 Explorer；Ctrl+f：文件；Ctrl+g：全文搜索；Ctrl+r：最近文件；Ctrl+w：只切目录。这些入口使用同一安全切换函数，不加载会话。

已有 Shell 的 cwd 和进程不变。新终端使用编辑器的新 cwd；终端窗口标题和列表显示所属目录。编辑器中打开终端时优先复用当前项目的 Shell，不误用其他项目的最近 Shell；Space tl 仍可显式选择其他项目的旧终端。切回原项目可以复用它的终端。

注意：Shell 内自行 cd 后，终端的项目归属标签仍记录创建时目录，编辑器不会强制追踪或改写 Shell cwd。

## 终端字符错位修复

原全局 Starship 配置把 Git 状态符号设为 U+200B 零宽空格，Neovim 显示为 `<200b>`，造成提示符宽度不一致。没有修改全局配置或 fish function；新增 `~/.config/nvim/starship-terminal.toml`，只通过编号式终端的 STARSHIP_CONFIG 环境变量使用。状态符号改为可见的 ! ? ~ + > -。

新建 Shell 自动生效。已有 Shell/任务不被重启；若想修复一个仍使用旧提示符的空闲 fish，可自行执行：

```fish
set -gx STARSHIP_CONFIG ~/.config/nvim/starship-terminal.toml
```

不要在 Codex 或运行中的程序里输入此命令。专用提示符是原配置的副本，今后可独立编辑；不会自动同步全局 Starship 的后续变更。

## 版本、配置与回滚

- Diffview：`4516612fe98ff56ae0415a259ff6361a89419b0a`
- Harpoon2（harpoon2 分支）：`87b1a3506211538f460786c23f98ec63ad9af4e5`
- 复用 Snacks：`882c996cf28183f4d63640de0b4c02ec886d01f2`

修改：lazyvim.json、lazy-lock.json、lua/config/keymaps.lua、lua/plugins/appearance.lua、lua/workspace/terminals.lua。
新增：lua/plugins/{diffview,harpoon,productivity}.lua、lua/workspace/productivity.lua、starship-terminal.toml、本文档。

完整配置备份：`/home/xl244/.local/state/nvim/config-backups/productivity-20261123-004217/`。仅新增两个锁定项，已有插件 commit 未变。需要回滚时先保存文件、安排好运行任务，再恢复备份目录和锁文件；之后 `:Lazy restore` 恢复锁定版本。不要在活跃终端中强制重载，也不需要删除插件或草稿数据。

## 测试与性能

已在临时 Git 仓库验证：新增／修改文件列表、文件与仓库历史、指定提交范围差异、关闭返回原 Tabpage，磁盘/Git 状态与未保存 Buffer 均保持。
Harpoon：多文件、去重、项目隔离、选择、独立进程重启恢复、缺失文件提示。
Scratch：两份不同语言草稿、隐藏保存和恢复；按项目筛选。真实 Projects 扫描能发现 dataApi；临时 A/B 项目切换后旧 Shell 的实际 PWD 不变、进程仍运行，新 Shell cwd 正确，返回 A 复用 A 的终端。
所有关键键位保持，Lua 语法检查通过；nvim . 的 Go LSP/诊断、dropbar、动画开关与 Prettier 格式化复测通过，剪贴板配置未改动。新提示符在相同脏 Git 仓库的 U+200B 数量从 2 降为 0。没有执行真实业务仓库的 Git 写操作，没有发起模型请求，没有修改 Codex 配置／认证／MCP／Skills。

相同 headless 初始化+VeryLazy 后退出的测试，前后各 5 次，中位数 **119.59ms → 122.06ms**。约 2.5ms 差异属于小幅波动，未见明显启动开销；不包含首次打开新插件和项目 LSP 的耗时。

需人工验收：Windows Terminal 实际字体／提示符重绘、Alt/F8 传递、Codex/fzf 长时间交互，真实大型仓库的历史加载与合并冲突审查观感。本次没有人为在业务项目制造冲突。

官方参考：[Diffview](https://github.com/sindrets/diffview.nvim)、[Harpoon2](https://github.com/ThePrimeagen/harpoon/tree/harpoon2)、[Snacks Scratch](https://github.com/folke/snacks.nvim/blob/main/docs/scratch.md)。
