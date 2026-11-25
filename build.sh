#!/usr/bin/env bash
# 便捷入口：转发给 Makefile
#   ./build.sh            # 生成 tex 并编译 PDF
#   ./build.sh tex        # 只生成 tex/*.tex 与 main.tex
#   ./build.sh clean      # 清理
set -euo pipefail
cd "$(dirname "$0")"
exec make "$@"
