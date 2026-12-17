# project-manager

> 本地多项目管理插件（Claude Code Plugin）。用 `/pm <子命令>` 管理多个项目：**每个项目一个文件夹，进度实时写盘**。

## 这是什么

`project-manager` 是一个给 [Claude Code](https://claude.com/claude-code) 用的插件，提供一个 `/pm` 命令，帮你长期管理多个项目。核心设计：

- **一项目一文件夹** —— 每个项目是主目录下的一个子文件夹，结构清晰
- **状态落盘** —— 进度存在每个项目的 `status.md` 文件里，不依赖 AI 的对话记忆，跨会话不丢
- **命令驱动** —— 所有操作走 `/pm <子命令>`，不需要记提示词
- **fzf 交互** —— 加载 / 切换 / 查看 / 归档 / 删除 / 完成任务时弹出列表，用 ↑/↓ 键选择

## 功能特性

- ✅ 新建 / 加载 / 切换项目
- ✅ 记录进度（实时写盘，带时间戳）
- ✅ 任务清单管理（添加 / 完成）
- ✅ 项目状态机：`待启动 / 进行中 / 阻塞 / 已完成 / 已归档`
- ✅ 周回顾、风险扫描
- ✅ 搜索、按状态筛选
- ✅ 归档 / 删除（删除需二次确认，防误删）

## 依赖

| 依赖 | 用途 | 安装 |
|---|---|---|
| Claude Code | 运行环境 | 见官网 |
| fzf | 上下键交互选择 | 见下方 |

### 安装 fzf

```bash
# Ubuntu / Debian
sudo apt install fzf

# macOS
brew install fzf
```

确认安装成功：

```bash
fzf --version
```

## 安装插件

本仓库即是一个 Claude Code **插件（plugin）**：根目录含 `.claude-plugin/plugin.json`，`commands/` 下是 `/pm` 命令。

### 方式一：本地安装（个人使用，推荐）

放入 Claude Code 的本地插件目录（`~/.claude/skills/`，即 `claude plugin init` 的默认位置），下次会话自动加载为 `project-manager@skills-dir`：

```bash
git clone https://github.com/maengyi-kim/claude-project-manager.git
mkdir -p ~/.claude/skills
cp -r claude-project-manager ~/.claude/skills/project-manager

# 或改用软链接，方便后续 git pull 更新：
# ln -s "$(pwd)/claude-project-manager" ~/.claude/skills/project-manager
```

校验插件格式是否合规：

```bash
claude plugin validate ~/.claude/skills/project-manager
```

### 方式二：从 marketplace 安装（发布后）

```bash
/plugin install project-manager --marketplace maengyi-kim/claude-project-manager
```

> 方式二需要仓库根目录按 marketplace 规范提供 `.claude-plugin/marketplace.json` 并发布后可用。

## 快速开始

重启 Claude Code 后，在对话框输入：

```text
/pm help                  # 查看全部子命令
/pm new 我的项目           # 新建一个项目
/pm load                  # 加载项目（弹 fzf 列表，上下键选）
/pm log 写完了需求文档      # 记录一条进度
/pm list                  # 查看所有项目总览
```

## 命令参考

| 命令 | 说明 |
|---|---|
| `/pm help` | 查看全部子命令及用法 |
| `/pm set-root <路径>` | 设置主目录（所有项目的父目录） |
| `/pm list` | 列出所有项目及状态总览 |
| `/pm new <名称>` | 新建项目（自动生成 status.md） |
| `/pm load` | 加载项目（fzf 选择，并显示详情） |
| `/pm switch` | 切换项目（fzf 选择，仅换当前项目） |
| `/pm show` | 查看项目详情（fzf 选择） |
| `/pm log <内容>` | 记录进度（实时写盘，带时间戳） |
| `/pm task add <内容>` | 向当前项目添加任务 |
| `/pm task done` | 完成任务（fzf 列出未完成任务供选择） |
| `/pm status <状态>` | 修改当前项目状态 |
| `/pm review` | 周回顾：完成 / 滞后 / 风险 / 下周重点 |
| `/pm risk` | 风险扫描：列出阻塞或有卡点的项目 |
| `/pm archive` | 归档项目（fzf 选择，移入 `归档/`） |
| `/pm delete` | 删除项目（fzf 选择，需二次确认） |
| `/pm find <关键词>` | 按名称搜索项目 |
| `/pm filter <状态>` | 按状态筛选项目 |

**状态取值**：`待启动`、`进行中`、`阻塞`、`已完成`、`已归档`

## 工作原理

```
主目录（默认 ~/Development/ws_claude，可用 set-root 修改）
├── 项目A/
│   └── status.md      ← 该项目的状态、任务、进度日志
├── 项目B/
│   └── status.md
└── 归档/               ← 已归档项目
    └── 项目C/
```

插件结构（命令内统一用 `${CLAUDE_PLUGIN_ROOT}` 引用插件根目录，避免硬编码安装路径）：

```
project-manager/
├── .claude-plugin/plugin.json   # 插件 manifest
├── commands/pm.md               # /pm 命令本体（子命令路由 + 规则）
├── scripts/pick_project.sh      # fzf 选择器
└── templates/status_template.md # status.md 模板
```

## 配置

配置文件位置：`~/.project-manager/config.json`

```json
{
  "root": "/home/you/Development/ws_claude",
  "active": "项目A"
}
```

| 字段 | 说明 |
|---|---|
| `root` | 主项目目录（所有项目的父目录） |
| `active` | 当前活动项目名（可为空字符串） |

> 修改主目录更推荐用 `/pm set-root <路径>`，它会自动写回配置。

## status.md 格式

每个项目一个 `status.md`，头部 YAML 给 AI 解析，正文给人看：

```markdown
---
name: 项目名
status: 进行中
priority: 高
due: 2026-01-15
tags: [副业, 学习]
created: 2026-12-17
updated: 2026-12-17
---

# 项目名

## 目标
一句话说明要达成什么。

## 任务
- [ ] 任务1
- [x] 任务2

## 卡点
无

## 进度日志
### 2026-12-17 18:30
- 完成：xxx
- 下一步：xxx
```

## 常见问题

**Q：重启后 `/pm` 没出现？**
用 `claude plugin list` 确认 `project-manager@skills-dir` 已启用；再跑 `claude plugin validate ~/.claude/skills/project-manager` 检查格式，然后重启 Claude Code。

**Q：fzf 报 `inappropriate ioctl for device`？**
fzf 需要真实终端。在 Claude Code 的交互式会话里正常；在无 TTY 环境（CI、后台脚本）不可用，属正常现象。

**Q：怎么改主目录？**
`/pm set-root <新路径>`。

**Q：删除项目能恢复吗？**
删除是永久操作（不经过回收站），所以插件强制二次确认。重要项目建议先归档而不是删除。

## License

MIT
