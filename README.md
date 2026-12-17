# project-manager

本地多项目管理插件。用 `/pm <子命令>` 管理多个项目：每个项目一个文件夹，进度实时写盘。

## 命令

| 命令 | 作用 |
|---|---|
| `/pm help` | 查看全部子命令 |
| `/pm set-root <路径>` | 设置主目录（默认 `~/Development/ws_claude`） |
| `/pm list` | 列出所有项目 |
| `/pm new <名称>` | 新建项目 |
| `/pm load` | 加载项目（fzf 上下键选择） |
| `/pm switch` | 切换项目（fzf 选择） |
| `/pm show [名称]` | 查看详情 |
| `/pm log <内容>` | 记录进度（实时写盘） |
| `/pm task add <内容>` | 添加任务 |
| `/pm task done` | 完成任务（fzf 选择） |
| `/pm status <状态>` | 改状态 |
| `/pm review` | 周回顾 |
| `/pm risk` | 风险扫描 |
| `/pm archive <名称>` | 归档 |
| `/pm delete <名称>` | 删除（二次确认） |
| `/pm find <关键词>` | 搜索 |
| `/pm filter <状态>` | 按状态筛选 |

## 文件

- `commands/pm.md` — `/pm` 命令本体
- `scripts/pick_project.sh` — fzf 选择器
- `templates/status_template.md` — status.md 模板
- 配置：`~/.project-manager/config.json`（root + active）

## 依赖

- `fzf`（已装在 `~/.local/bin/fzf`）
- 交互式选择（load/switch/task done）需要在**真实终端**里运行。
