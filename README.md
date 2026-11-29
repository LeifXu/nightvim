# nightvim

基于 [LazyVim](https://github.com/LazyVim/LazyVim) 定制的个人全栈 Neovim 配置，面向 **Go / Python / TypeScript / Vue / SQL / Shell** 开发，主打 **cwd 范围隔离的工作区体验、编号式多 fish 终端、效率插件工作流、克制的视觉增强**，以及完整的 **中文 `which-key` 提示**。

---

## 核心特性

### 1. 全栈语言与诊断支持
- **内置语言 Extras**：Go (`gopls`)、Python (`basedpyright` + `ruff`)、TypeScript、Vue、JSON、YAML、TOML、Markdown、SQL。
- **扩展工具链**：补充配置 `bashls`、`shfmt`、`prettier`、`sql-formatter`；`gopls` 支持脱离 `go.mod` 的单文件模式。
- **补全与诊断**：基于 `blink.cmp` 自动展示文档与函数签名；LSP 诊断同时启用行内 `virtual_text` 与当前行 `virtual_lines`。
- **测试与调试**：集成 `nvim-dap` 与 `neotest`（测试快捷键前缀调整为 `<leader>T`，与终端前缀 `<leader>t` 分离）。

### 2. 工作区与多终端管理
- **明确目录范围**：将 `root_spec` 固定为 `cwd`，Explorer、Bufferline、文件/全文搜索和最近文件均聚焦当前工作目录；`nvim <dir>` 启动时直接打开项目入口文件，不自动弹出侧边栏或 Dashboard。
- **编号式多 fish 终端**：支持新建、按编号/目录/状态切换、重命名、隐藏保活、右侧/底部停靠以及独立尺寸记忆，并附带专用提示符配置 [starship-terminal.toml](starship-terminal.toml)。
- **窗口管理**：提供窗口最大化/恢复、保活隐藏终端、快速分屏及多窗 Diff 对照。

### 3. 效率工作流
- **Git 审查（Diffview）**：采用“审查优先”的独立 Tabpage 布局查看工作区改动与提交历史，不改动原编辑窗口和终端状态。
- **高频文件跳转（Harpoon2）**：按项目目录隔离保存标记文件，支持 `<leader>1`–`9` 瞬时跳转。
- **草稿本与项目切换（Snacks）**：按项目隔离的 Markdown / 多语言命名 Scratch；项目切换仅切换 `cwd` 并更新文件视图，不中断已有终端进程。
- **剪贴板与注释标签**：`yanky.nvim` 管理 Vim 内部复制历史；`todo-comments.nvim` 增强 `TODO` / `HACK` / `ERROR` / `BUG` / `FIX` 语义高亮与检索。

### 4. 视觉打磨与中文提示
- **主题与导航**：`tokyonight-night` 配色、`dropbar.nvim` 面包屑符号导航、简洁无图标 `bufferline`。
- **克制动效**：`Snacks` 平滑滚动 / 缩进范围 / 同符号高亮 / Zen 模式、`smear-cursor` 光标拖尾、原生复制高亮；所有效果均有独立开关，自动排除终端、浮窗与大文件（`>= 10000` 行）。
- **中文键位提示**：通过 [lua/plugins/which-key-zh.lua](lua/plugins/which-key-zh.lua) 提供完整的中文 `which-key` 分组与按键说明。
- **WSL / Windows 剪贴板隔离**：默认保持 Vim 原生寄存器独立，不污染删除/修改寄存器；需要与系统剪贴板交互时使用 `<leader>y` / `<leader>p`（终端内使用 `Alt+p`）。

---

## 环境依赖

- **Neovim** `>= 0.11.0`（使用 `vim.hl.on_yank`、`virtual_lines` 等 0.11 API）
- **基础工具**：`git`、`ripgrep`、`fd`、C 编译器（用于 Tree-sitter 解析器编译）、`node` / `npm`
- **终端与 Shell**：
  - `fish`（内置终端默认使用 `/usr/bin/fish`）
  - 推荐支持 TrueColor 的终端与 Nerd Font 字体
  - 可选：`starship`（用于内置终端提示符）
- **WSL 剪贴板**：默认通过 `powershell.exe` 桥接 Windows 剪贴板

---

## 安装与使用

### 1. 备份原有配置

```bash
mv ~/.config/nvim{,.bak}
mv ~/.local/share/nvim{,.bak}
mv ~/.local/state/nvim{,.bak}
mv ~/.cache/nvim{,.bak}
```

### 2. 克隆配置

```bash
git clone https://github.com/LeifXu/nightvim.git ~/.config/nvim
```

### 3. 启动初始化

```bash
nvim
```

首次启动会自动引导安装 `lazy.nvim` 与锁定在 [lazy-lock.json](lazy-lock.json) 中的插件。如需校验依赖状态，可在 Neovim 中执行 `:checkhealth`。

### 跨环境适配说明

如在 **非 WSL（纯 Linux / macOS）** 或 **非 fish** 环境下使用，建议按需调整以下 3 处：

1. **系统剪贴板**（[lua/config/options.lua](lua/config/options.lua)）：移除或替换 `vim.g.clipboard` 中的 `WSL Windows` 配置。
2. **内置终端 Shell**（[lua/plugins/workspace.lua](lua/plugins/workspace.lua)）：将 `terminal.shell` 从 `"/usr/bin/fish"` 改为你常用的 Shell（如 `zsh` / `bash`）。
3. **Python LSP 路径**（[lua/plugins/languages.lua](lua/plugins/languages.lua)）：`basedpyright` 默认指向本机路径 `~/.local/share/nvim/tools/node_modules/.bin/basedpyright-langserver`，新环境可直接改为由 Mason 管理或安装到相同路径。

---

## 常用快捷键速览

`Leader` 键为 `Space`，插入模式按 `jk` 返回 Normal 模式。

| 分类 | 快捷键 | 功能 |
|---|---|---|
| **文件与搜索** | `Space e` / `Space Space` / `Space sg` | 文件树 / 查找文件 / 全文搜索（当前目录） |
| | `Space ,` / `Space fr` / `Space fp` | 切换 Buffer / 最近文件 / 切换项目 |
| **窗口与 Buffer** | `Ctrl+h/j/k/l` | 切换窗口焦点 |
| | `Space wv` / `Space ws` / `Space wm` | 垂直分屏 / 水平分屏 / 最大化或恢复窗口 |
| | `Shift+h` / `Shift+l` / `Space bd` | 切换 Buffer / 关闭 Buffer（终端中为隐藏） |
| **多终端** | `Space tt` / `Alt+t` / `Space tn` | 显示或隐藏终端 / 新建 fish 终端 |
| | `Space tl` / `Space tv` / `Space th` | 选择终端 / 右侧停靠 / 底部停靠 |
| | `Alt+o` / `F8` | 在编辑区与终端之间快速切换焦点 |
| **剪贴板** | `Space y` / `Space p` / `Space sy` | 复制到系统剪贴板 / 粘贴 / Yank 历史 |
| **效率工具** | `Space H` / `Space h` / `Space 1`–`9` | 加入 Harpoon / 管理列表 / 快速跳转 |
| | `Space gV` / `Space gF` / `Space gH` | Diffview 工作区审查 / 当前文件历史 / 仓库历史 |
| | `Space .` / `Space S` / `Space fN` | 默认 Scratch / 选择项目 Scratch / 新建命名 Scratch |
| **测试与调试** | `Space T...` / `Space d...` | Neotest 测试操作 / DAP 调试操作 |
| **视觉开关** | `Space uM` / `Space uB` / `Space uS` | 光标拖尾 / 面包屑 / 平滑滚动 |
| | `Space uW` / `Space uD` / `Space uz` / `Space uY` | 符号高亮 / Dim / Zen 模式 / 复制高亮 |

完整键位说明见 [KEYMAPS.md](KEYMAPS.md)。

---

## 目录结构

```text
.
├── init.lua                        # 入口：启动工作区初始化与 lazy.nvim 引导
├── lazyvim.json                    # 启用的 LazyVim 官方 Extras 清单
├── lazy-lock.json                  # 插件精确版本锁文件
├── starship-terminal.toml          # 内置编号终端专用的 Starship 提示符配置
├── stylua.toml                     # Lua 格式化配置
├── KEYMAPS.md                      # 完整快捷键与工作区说明
├── PRODUCTIVITY.md                 # Diffview / Harpoon2 / Scratch / 项目切换指南
├── VISUAL-ENHANCEMENTS.md          # 视觉增强配置、开关与验证记录
└── lua/
    ├── config/
    │   ├── autocmds.lua            # 外部文件自动刷新、原生复制高亮
    │   ├── keymaps.lua             # 全局键位、终端/窗口控制与 cwd 范围映射
    │   ├── lazy.lua                # lazy.nvim 启动配置
    │   └── options.lua             # 基础选项、Python 工具链与 WSL 剪贴板
    ├── plugins/
    │   ├── appearance.lua          # TokyoNight、Snacks 动效、smear-cursor、dropbar、bufferline
    │   ├── comment-tags.lua        # todo-comments 语义标签与检索
    │   ├── completion.lua          # blink.cmp 补全与签名窗口
    │   ├── diagnostics.lua         # LSP 诊断样式与 gopls 单文件支持
    │   ├── diffview.lua            # 审查优先的 Diffview 配置
    │   ├── harpoon.lua             # 按项目目录隔离的 Harpoon2 配置
    │   ├── languages.lua           # LSP、Mason、formatter 与 linter 定制
    │   ├── neotest.lua             # Neotest 前缀重映射至 <leader>T
    │   ├── productivity.lua        # Snacks Scratch 与项目发现配置
    │   ├── sidekick.lua            # 显式禁用 sidekick.nvim 与 neo-tree.nvim
    │   ├── which-key-zh.lua        # 中文 which-key 提示词典
    │   ├── workspace.lua           # Snacks Explorer/Terminal 与 Bufferline 目录过滤
    │   └── yanky.lua               # 独立于系统剪贴板的 Yank 历史
    └── workspace/                  # 工作区核心模块（启动、目录范围、终端、窗口、效率工具）
```

---

## 详细文档

- [KEYMAPS.md](KEYMAPS.md) — 完整键盘映射、文件树、窗口对照与终端管理指南
- [PRODUCTIVITY.md](PRODUCTIVITY.md) — Git 审查（Diffview）、Harpoon2、Scratch 与项目切换详解
- [VISUAL-ENHANCEMENTS.md](VISUAL-ENHANCEMENTS.md) — 视觉与导航增强参数、开关及性能验证记录

---

## License

本项目遵循 [Apache License 2.0](LICENSE)。
