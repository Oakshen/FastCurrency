#!/bin/bash

# FastCurrency 简化构建脚本
# 快速构建应用并创建DMG

set -e

echo "🚀 开始构建 FastCurrency..."

# 配置
PROJECT_NAME="FastCurrency"
BUILD_DIR="Release"
VERSION=$(date +"%Y.%m.%d")

# 清理
echo "🧹 清理旧文件..."
rm -rf build
rm -rf DerivedData
rm -f *.dmg

# 构建Release版本
echo "🔨 构建Release版本..."
xcodebuild -project FastCurrency.xcodeproj -scheme FastCurrency -configuration Release clean build

# 查找构建的应用
BUILT_APP=$(find ~/Library/Developer/Xcode/DerivedData -name "FastCurrency.app" -path "*/Products/Release/*" | head -1)

if [ -z "$BUILT_APP" ]; then
    echo "❌ 找不到构建的应用文件"
    exit 1
fi

echo "📱 找到应用: $BUILT_APP"

# 创建构建目录
mkdir -p $BUILD_DIR
cp -R "$BUILT_APP" "$BUILD_DIR/"

# 创建DMG
echo "💿 创建DMG..."
DMG_NAME="FastCurrency_v${VERSION}.dmg"

hdiutil create -volname "FastCurrency" -srcfolder "$BUILD_DIR" -ov -format UDZO "$DMG_NAME"

echo "✅ 构建完成!"
echo "📦 输出文件: $DMG_NAME"
ls -lh "$DMG_NAME"

echo ""
echo "🎯 下一步："
echo "1. 测试 DMG 文件"
echo "2. 创建 GitHub Release"
echo "3. 上传 $DMG_NAME 到 Release"
