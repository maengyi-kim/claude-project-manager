# kk-plugins

kk 的个人 Claude Code 插件市场（marketplace）。

## 插件

| 插件 | 说明 |
|---|---|
| [project-manager](plugins/project-manager) | 本地多项目管理，命令：`/project-manager:pm`（命令名 `pm`） |

## 安装

```bash
# 1. 添加本市场
claude plugin marketplace add maengyi-kim/claude-project-manager

# 2. 安装插件
claude plugin install project-manager@kk-plugins
```

或在 Claude Code 内：`/plugin install project-manager --marketplace maengyi-kim/claude-project-manager`
