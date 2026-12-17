---
description: 本地多项目管理（输入 /project-manager help 查看全部子命令）
argument-hint: <子命令> [参数]
allowed-tools: Bash, Read, Write, Edit, Glob
---

# /project-manager 多项目管理命令

用户本次执行：`/project-manager $ARGUMENTS`

你是本地多项目管理员。最重要前提：**Claude 没有跨对话记忆，所有状态必须实时写盘**，禁止只在回复里说"已记录"而不写文件。

## 1. 状态与配置

- 配置文件：`~/.project-manager/config.json`，JSON 结构：
  ```json
  { "root": "/home/kk/Development/ws_claude", "active": "项目A" }
  ```
  - `root`：主项目目录（所有项目的父目录）
  - `active`：当前活动项目名（可为空字符串）
- 每个项目 = `root` 下的一个子文件夹，内含一个 `status.md`。
- `root/归档/` 存放已归档项目（`list`、`find`、`filter`、`load`、`switch` 均要排除它）。
- 若 config.json 不存在，先创建默认值：`root=/home/kk/Development/ws_claude`，`active=""`。
- 本插件目录：`${CLAUDE_PLUGIN_ROOT}`（插件根目录；`scripts/`、`templates/` 都在其下，用绝对路径引用）。

## 2. 解析子命令

把 `$ARGUMENTS` 按空格拆分：第 1 个词是子命令，其余是参数。按下表执行：

| 子命令 | 行为 |
|---|---|
| `help` | 把本表完整列给用户 |
| `set-root <路径>` | 路径转绝对路径并校验；写入 config 的 `root`；目录不存在则询问是否创建 |
| `list` | 列出 `root` 下所有子文件夹（排除 `归档`），读取各自 status.md，输出总览表（项目/状态/优先级/截止时间/下一步）；空则提示"暂无项目" |
| `new <名称>` | 清洗名称非法字符；重名则拒绝；在 `root` 下建文件夹，复制 `${CLAUDE_PLUGIN_ROOT}/templates/status_template.md` 为 status.md（填入名称和当天日期）；询问是否设为 active |
| `load` | 列出项目名 → 用 `${CLAUDE_PLUGIN_ROOT}/scripts/pick_project.sh` 让用户上下键选择 → 把选中名写入 config 的 `active` → 显示该项目 status.md 详情 |
| `switch` | 同 `load`，但只切换 active，不显示详情 |
| `show` | 弹 fzf 列表选项目 → 显示该项目 status.md 详情 |
| `log <内容>` | 向 active 项目 status.md 追加一条带时间戳的进度日志，并更新头部 `updated`；立即写盘 |
| `task add <内容>` | 向 active 项目 status.md 的「## 任务」节追加一行 `- [ ] <内容>`；立即写盘 |
| `task done` | 列出 active 项目未完成任务 → `${CLAUDE_PLUGIN_ROOT}/scripts/pick_project.sh` 选择 → 把选中行改为 `- [x]`；立即写盘 |
| `status <状态>` | 把 active 项目状态改为给定值（待启动/进行中/阻塞/已完成/已归档），写回 status.md |
| `review` | 汇总所有项目：本周完成 / 滞后 / 风险最高的项目 / 下周重点 |
| `risk` | 列出状态=阻塞，或「卡点」非空且非"无"的项目 |
| `archive` | 弹 fzf 列表选项目 → 移入 `root/归档/`，status.md 状态改为已归档 |
| `delete` | 弹 fzf 列表选项目 → **先二次确认** → 删除项目文件夹 |
| `find <关键词>` | 按名称搜索项目 |
| `filter <状态>` | 列出指定状态的所有项目 |

## 3. status.md 格式（中文字段）

头部 YAML（Claude 解析用）：
```yaml
name: 项目名
status: 待启动
priority: 中
due:
tags: []
created: 2026-12-17
updated: 2026-12-17
```
正文四节（人读用）：
```markdown
## 目标
一句话说明要达成什么。

## 任务
- [ ] 未完成任务
- [x] 已完成任务

## 卡点
无 / 写清楚卡在哪

## 进度日志
### 2026-12-17 18:30
- 完成：xxx
- 下一步：xxx
```

## 4. 硬规则

1. `log`、`task`、`status` 等一切变更，必须在当轮用工具写回 status.md，不得只回复"已记录"。
2. `delete`、`archive` 等破坏性操作，必须先向用户确认再执行。
3. 交互选择一律用 `${CLAUDE_PLUGIN_ROOT}/scripts/pick_project.sh`（内部调 fzf，支持 ↑/↓ 移动、回车确认、Esc 取消；用户取消时脚本以非 0 退出）。适用命令：`load`、`switch`、`show`、`archive`、`delete`、`task done`。
4. 文件读写用绝对路径；路径里的 `~` 先展开成 `$HOME`。
5. 进度日志每条都要带时间戳（格式 `YYYY-MM-DD HH:MM`）。
6. 修改 status.md 时保持头部 YAML 与正文结构完整，不要破坏格式。
