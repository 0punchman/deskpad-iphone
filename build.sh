#!/bin/bash
# 编译 DeskPad iPhone 成 .app（无需完整 Xcode，仅需 Command Line Tools）
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

TARGET="arm64-apple-macos13.0"
BUILD="$ROOT/build"
APP="$BUILD/DeskPad.app"
RESWIFT_DIR="$ROOT/ReSwiftSrc"

# 自动拉取 ReSwift 依赖（不纳入版本库）
if [ ! -d "$RESWIFT_DIR/ReSwift" ]; then
    echo "==> 拉取 ReSwift 依赖"
    git clone --depth 1 --branch 6.1.1 https://github.com/ReSwift/ReSwift.git "$RESWIFT_DIR"
fi

rm -rf "$BUILD"
mkdir -p "$BUILD"

echo "==> [1/4] 编译 ReSwift 模块"
RESWIFT_SRCS=$(find "$RESWIFT_DIR/ReSwift" -name "*.swift")
swiftc $RESWIFT_SRCS \
  -emit-module -module-name ReSwift \
  -emit-module-path "$BUILD/ReSwift.swiftmodule" \
  -emit-library -o "$BUILD/libReSwift.dylib" \
  -target "$TARGET" -O \
  -Xlinker -install_name -Xlinker "@rpath/libReSwift.dylib"

echo "==> [2/4] 编译 DeskPad 可执行文件"
DESKPAD_SRCS=$(find "$ROOT/DeskPad" -name "*.swift")
swiftc $DESKPAD_SRCS \
  -module-name DeskPad \
  -import-objc-header "$ROOT/DeskPad/DeskPad-Bridging-Header.h" \
  -Xcc -I"$ROOT/DeskPad" \
  -I "$BUILD" -L "$BUILD" -lReSwift \
  -target "$TARGET" -O \
  -Xlinker -rpath -Xlinker "@executable_path/../Frameworks" \
  -Xlinker -undefined -Xlinker dynamic_lookup \
  -o "$BUILD/DeskPad"

echo "==> [3/4] 组装 .app 包"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources"
cp "$BUILD/DeskPad" "$APP/Contents/MacOS/DeskPad"
cp "$BUILD/libReSwift.dylib" "$APP/Contents/Frameworks/libReSwift.dylib"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>DeskPad iPhone</string>
    <key>CFBundleDisplayName</key><string>DeskPad iPhone</string>
    <key>CFBundleExecutable</key><string>DeskPad</string>
    <key>CFBundleIdentifier</key><string>com.deskpadiphone.app</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0-iphone</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
</dict>
</plist>
PLIST

# 复用原版图标（如已安装）
if [ -f "/Applications/DeskPad.app/Contents/Resources/AppIcon.icns" ]; then
    cp "/Applications/DeskPad.app/Contents/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi

echo "==> [4/4] ad-hoc 签名（非沙箱）"
codesign --force --sign - "$APP/Contents/Frameworks/libReSwift.dylib"
codesign --force --sign - "$APP"

echo "完成: $APP"
