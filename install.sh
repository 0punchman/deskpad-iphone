#!/bin/bash
# 安装到 /Applications/DeskPad iPhone.app（非沙箱签名，屏幕录制授权可持久）
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/build/DeskPad.app"
DST="/Applications/DeskPad iPhone.app"

if [ ! -d "$SRC" ]; then
    echo "未找到 build 产物，请先运行 bash build.sh"; exit 1
fi

killall DeskPad >/dev/null 2>&1 || true
sleep 1

rm -rf "$DST"
cp -R "$SRC" "$DST"

# 非沙箱、稳定 ad-hoc 签名（屏幕录制授权才能记住）
codesign --force --sign - "$DST/Contents/Frameworks/libReSwift.dylib"
codesign --force --sign - "$DST"
codesign --verify --verbose "$DST"

# 清除旧授权 + 重新注册 LaunchServices
tccutil reset ScreenCapture com.deskpadiphone.app >/dev/null 2>&1 || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DST" || true

echo "已安装: $DST"
echo "首次运行后请在 系统设置 → 隐私与安全性 → 屏幕录制 中授权 DeskPad iPhone。"
open "$DST"
