#!/usr/bin/env bash
# pick_project.sh — 上下键选择器（基于 fzf）
# 用法：printf '项目A\n项目B\n' | pick_project.sh "选择项目"
# 输出：选中的那一行（stdout）；用户取消或无选项时以非 0 退出。
set -uo pipefail

prompt="${1:-选择}"

# 读取 stdin 并去掉空行
items=$(cat | sed '/^[[:space:]]*$/d')
if [ -z "$items" ]; then
  echo "（没有可选项）" >&2
  exit 1
fi

if ! command -v fzf >/dev/null 2>&1; then
  echo "错误：未找到 fzf，请先安装（本机应已装在 ~/.local/bin/fzf）" >&2
  exit 1
fi

selected=$(printf '%s\n' "$items" | fzf \
  --height=40% \
  --layout=reverse \
  --prompt="${prompt} ❯ " \
  --pointer='▶' \
  --marker='✔' \
  --no-multi || true)

if [ -z "$selected" ]; then
  exit 1   # 用户按 Esc / Ctrl-C 取消
fi

printf '%s' "$selected"
