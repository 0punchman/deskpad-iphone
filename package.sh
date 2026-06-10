#!/bin/bash
# 构建并打包成可分发的 zip（内含 DeskPad iPhone.app）
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

bash build.sh

DIST="$ROOT/dist"
rm -rf "$DIST"
mkdir -p "$DIST"
cp -R "$ROOT/build/DeskPad.app" "$DIST/DeskPad iPhone.app"

# 重新签名（拷贝后路径变了，确保签名有效）
codesign --force --sign - "$DIST/DeskPad iPhone.app/Contents/Frameworks/libReSwift.dylib"
codesign --force --sign - "$DIST/DeskPad iPhone.app"

# 用 ditto 打 zip 以保留 .app 结构与签名
cd "$DIST"
ZIP="DeskPad-iPhone-macos-arm64.zip"
rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent "DeskPad iPhone.app" "$ZIP"
echo "打包完成: $DIST/$ZIP"
ls -la "$DIST/$ZIP"
