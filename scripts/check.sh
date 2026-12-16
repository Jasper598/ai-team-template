#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

for file in README.md AGENTS.md; do
  [[ -s "$file" ]] || { echo "缺少 $file 或文件为空" >&2; exit 1; }
done

# 先查文件名，避免读取或打印本地配置内容。
env_files=$(git ls-files -- ':(glob)**/.env' ':(glob)**/.env.*' ':(exclude,glob)**/.env.example')
if [[ -n "$env_files" ]]; then
  echo "检测到受版本控制的环境配置，只允许无实值的 .env.example" >&2
  exit 1
fi

# 仅列出文件名。git grep 返回 1 表示没有匹配，其他错误须上报。
if git grep -IlE '^(<<<<<<< |>>>>>>> )' -- . ':(exclude,glob)**/.env*'; then
  echo "发现未处理的合并冲突标记" >&2
  exit 1
else
  status=$?
  [[ $status == 1 ]] || exit "$status"
fi

echo "基础检查通过"
