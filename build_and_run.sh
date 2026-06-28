#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "🔨 编译 MoodRadio..."
swift build --disable-sandbox -c debug

APP_NAME="MoodRadio"
APP_BUNDLE="build/${APP_NAME}.app"
EXE_PATH=".build/debug/${APP_NAME}"

echo "📦 打包 .app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

cp "$EXE_PATH" "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"

cp build/Info.plist "${APP_BUNDLE}/Contents/Info.plist"

if [ -d "MoodRadio/Assets.xcassets" ]; then
    cp -R "MoodRadio/Assets.xcassets" "${APP_BUNDLE}/Contents/Resources/"
fi

echo "✅ 构建完成: ${APP_BUNDLE}"

echo "🚀 启动应用..."
pkill -f MoodRadio || true
sleep 0.5
open "${APP_BUNDLE}"
