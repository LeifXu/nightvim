# 视觉与导航增强

保持 TokyoNight 与现有编号式 fish 终端，Codex 仍由你手动启动。没有升级已有插件；新增两个插件的 commit 已写入 lazy-lock.json。

## 功能与开关

| 功能 | 默认与参数 | 独立开关 |
|---|---|---|
| Snacks.scroll | 开；单次最长 120ms，step 8ms；连续滚动延迟阈值 100ms，最长 40ms，step 4ms；linear | Space uS |
| Snacks.indent | 开；单色细线，当前代码块适度突出，动画关闭，Markdown 排除 | Space ug |
| Snacks.words | 开；仅 Normal 模式，LSP documentHighlight，250ms 防抖 | Space uW |
| Snacks.zen | 手动；110 列专注窗口，临时隐藏状态栏等；不关闭底层终端进程 | Space uz |
| Snacks.dim | 默认关；仅代码范围；动画最长 100ms，step 8ms，outQuad | Space uD |
| smear-cursor | 开；仅普通代码窗口；stiffness 0.75、trailing_stiffness 0.55、damping 0.9、max_length 12、time_interval 17ms | Space uM 或 :SmearCursorToggle |
| dropbar | 开；相对当前目录路径最多 3 层，符号优先 LSP、Treesitter 回退；60ms 防抖，自动截断 | Space uB；Space cB 选择路径／符号 |
| 原生复制高亮 | 170ms，Visual 颜色组；只保留一个 TextYankPost 回调 | Space uY |

终端、Explorer、特殊 Buffer、浮动窗口排除动画。超过 10000 行或 Snacks 标识为 bigfile 的文件也排除新增动画与 dropbar。输入模式不做光标拖尾，不在窗口／Buffer 之间拉长拖尾，无粒子。Markdown 保留平滑滚动与面包屑，排除缩进线和 Dim。

`Space ua` 仍是 Snacks 动画总开关；smear-cursor 用自己的 `Space uM`。永久关闭可在 options.lua 设置 vim.g.visual_smear=false、vim.g.visual_dropbar=false、vim.g.visual_yank=false，或在 appearance.lua 关闭对应插件／Snacks 功能。

## 现有功能

Grug-far 已存在，沿用 Space sr；在界面中预览匹配、编辑替换表达式及过滤条件，确认后再手动执行替换，本次没有执行批量替换。
Flash 已存在，保留 s/S 等默认键位，没有 Terminal 模式映射。
Bufferline 保留现有目录过滤，文件名最多 22 字符，当前项加粗，移除文件图标和关闭图标，不新增动画。
未安装 tiny-glimmer：已有原生复制反馈足够，本次没有增加粘贴／删除动画，也未更改寄存器行为。

## 实际版本

下表以 git describe 和实际 HEAD 为准，版本标签后的后缀表示标签之后的提交；精确复现用 lazy-lock.json。

| 插件 | 描述 | commit |
|---|---|---|
| LazyVim | `stable` | `0fa4a847929f` |
| snacks.nvim | `stable-11-g882c996` | `882c996cf281` |
| smear-cursor.nvim | `v0.6.2-3-gf6cb57c` | `f6cb57c34226` |
| dropbar.nvim | `v14.2.1-18-g75df039` | `75df03973f3a` |
| tokyonight.nvim | `stable-28-gcdc07ac` | `cdc07ac78467` |
| bufferline.nvim | `v4.9.1` | `655133c3b4c3` |
| flash.nvim | `stable-32-g5f0f270` | `5f0f270fdc7c` |
| grug-far.nvim | `1.6.80` | `91b7e58b6ffc` |

## 配置与回滚

- lua/plugins/appearance.lua：样式、Snacks 参数、smear/dropbar 与独立开关。
- lua/config/autocmds.lua：复用原生复制高亮，170ms，排除终端。
- lua/config/keymaps.lua：新增 Space uY，并为旧终端映射清理增加存在性检查，避免删除不存在的映射；其他新键位位于插件规格。
- lazyvim.json：新增官方 ui.smear-cursor Extra。
- lazy-lock.json：新增两个插件锁定项，原有插件 commit 未改变。
- lua/workspace/ 全部文件与备份逐字节一致，原来的终端布局／进程管理未改动。

完整备份：`/home/xl244/.local/state/nvim/config-backups/visual-20261123-000723/`。回滚应在保存文件、安排好运行中的任务后执行，避免在活跃终端会话中强制重载。

## 性能与验证

同一环境，运行 Neovim headless 初始化并显式触发 VeryLazy 后退出，修改前后各 5 次；中位数分别为 **123.8ms / 120.5ms**。结果存在缓存与调度噪声，不代表加速，也不包含实际项目 LSP、Windows Terminal 绘制耗时。

通过：实际 PTY 中打开代码、Go 诊断、dropbar 函数层级和窄窗口截断、Dim 与拖尾开关、连续滚动、12000 行 Buffer 过滤、Explorer、独立终端隐藏和移动保持 job、Zen 开关后测试 Shell 仍运行、Esc/Ctrl+C 无终端映射、关键快捷键仍在、Markdown 渲染、15 个 Lua 文件语法检查。Sidekick/Neo-tree 继续禁用。

剪贴板配置与备份逐字节一致；普通 yank 的 Vim 寄存器行为已检查。未写入 Windows 剪贴板，以免改变你当前复制的内容。

测试时重定向交互式 UI 输出的方式出现异常退出，旧视觉配置也可复现；正常 PTY 测试完成。没有因此修改 Neovim 或系统设置。

需要人工验收：Windows Terminal 中拖尾字体块效果、滚动自然程度、多窗口切换体感、中文输入、实际 Codex/fzf 长时间 TUI 交互。自动化只验证启用状态、过滤、进程和无错误，不代替视觉验收。

官方参考：[smear-cursor](https://github.com/sphamba/smear-cursor.nvim)、[dropbar](https://github.com/Bekaboo/dropbar.nvim)。

## 升级复查补充（2026-11-23）

40 个活动插件已拉取并核对最新目标，插件提交均已是最新。修复了目录启动时 FileType 事件被抑制的问题（startup.lua 的 VimEnter 增加 nested=true），并补齐 XML 所需的 DTD 解析器。细节、完整版本和备份见 UPGRADE-REPORT.txt。上述“workspace 未改动”指视觉增强当轮；本轮仅对 startup.lua 做了这一处修复。

光标拖尾微调：长度上限 8 → 12，stiffness 0.75、trailing_stiffness 0.55；开启相邻行拖尾，使普通移动更容易观察。输入模式、终端、浮窗与大文件排除规则不变。
