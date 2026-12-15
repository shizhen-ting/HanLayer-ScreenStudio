#!/bin/bash
# 官方更新后重新汉化已安装的 Screen Studio。
# 优先使用汉层 HanLayer.app 内置引擎；若尚未安装，则使用 build-engine 产物。
set -e
APP="${1:-/Applications/Screen Studio.app}"
R="$(cd "$(dirname "$0")" && pwd)"
ENGINE="/Applications/汉层 HanLayer.app/Contents/Resources/engine/sszh-engine"
[ -x "$ENGINE" ] || ENGINE="$R/build-engine/dist/sszh-engine"
if [ ! -x "$ENGINE" ]; then
  echo "找不到汉化引擎。请先安装「汉层 HanLayer.app」，或运行 ./build.sh 构建。"
  exit 1
fi
exec "$ENGINE" "$APP"
