#!/bin/bash
# 在 macOS 上把 RexApp/main.swift 编译成未签名 IPA。
# 用法: bash ios/build-ipa.sh  (在仓库根目录执行)
set -euo pipefail

APP_NAME="Rex"
SRC_DIR="ios/RexApp"
BUILD_DIR="ios/build"
APP_DIR="$BUILD_DIR/Payload/$APP_NAME.app"

rm -rf "$BUILD_DIR"
mkdir -p "$APP_DIR"

SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path)"
echo "SDK: $SDK_PATH"

swiftc \
  -sdk "$SDK_PATH" \
  -target arm64-apple-ios16.0 \
  -O \
  -o "$APP_DIR/$APP_NAME" \
  "$SRC_DIR/main.swift"

cp "$SRC_DIR/Info.plist" "$APP_DIR/Info.plist"
# 图标从站里现拉(仓库只存文本),512 原图 + sips 放大一份 1024
curl -fsSL "https://rex.jane77u.gq/app-icons/rex-mulberry-v1-512.png" -o "$APP_DIR/AppIcon512.png"
cp "$APP_DIR/AppIcon512.png" "$APP_DIR/AppIcon1024.png"
sips -z 1024 1024 "$APP_DIR/AppIcon1024.png" >/dev/null

# 未签名 IPA:Payload 文件夹打包即可,签名交给 AltStore/SideStore
cd "$BUILD_DIR"
zip -qr "../$APP_NAME.ipa" Payload
cd - >/dev/null

echo "Done: ios/$APP_NAME.ipa"
ls -lh "ios/$APP_NAME.ipa"
