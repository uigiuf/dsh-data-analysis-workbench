#!/usr/bin/env bash
# 安装 dsh-data-analysis-workbench Skill 到 DeepSeek Harness
set -euo pipefail

SKILL_NAME="data-analysis-workbench"
SKILLS_DIR="${DSH_HOME:-$HOME/.dsh}/skills"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$SKILL_NAME"

if [[ ! -d "$SRC_DIR" ]]; then
  echo "错误：找不到 $SRC_DIR" >&2
  echo "请在仓库根目录下运行本脚本。" >&2
  exit 1
fi

mkdir -p "$SKILLS_DIR"
cp -R "$SRC_DIR" "$SKILLS_DIR/"

echo "✅ 已安装到 $SKILLS_DIR/$SKILL_NAME"
echo ""
echo "重启 DeepSeek Harness（或刷新会话）后即可在可用 skill 里看到「data-analysis-workbench」。"
echo "Python 环境与依赖由 Agent 在分析时自动探测并安装，无需手动配置。"
