#!/bin/bash
# 切换 DeskPad iPhone 虚拟显示器的分辨率（默认强制高清/retina）
# 用法:
#   bash res.sh 540 1170       高清 540x1170（最小清晰竖屏）
#   bash res.sh 645 1398       高清 645x1398
#   bash res.sh 480 1040 1x    480x1040（最小可用，但不清晰）
#   bash res.sh                列出所有可用竖屏尺寸
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$ROOT/setres"
if [ ! -x "$BIN" ] || [ "$ROOT/setres.swift" -nt "$BIN" ]; then
    swiftc -O "$ROOT/setres.swift" -o "$BIN"
fi
if [ $# -eq 0 ]; then
    "$BIN" 0 0
else
    "$BIN" "$@"
fi
