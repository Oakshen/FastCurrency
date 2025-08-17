#!/bin/bash

# FastCurrency Release Build Script
# 用于构建和打包 FastCurrency.dmg

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 开始构建 FastCurrency Release...${NC}"

# 配置变量
PROJECT_NAME="FastCurrency"
SCHEME_NAME="FastCurrency"
CONFIGURATION="Release"
BUILD_DIR="build"
DERIVED_DATA_PATH="DerivedData"
APP_NAME="FastCurrency.app"
DMG_NAME="FastCurrency"
VERSION=$(date +"%Y.%m.%d")

# 清理之前的构建
echo -e "${YELLOW}🧹 清理之前的构建文件...${NC}"
rm -rf $BUILD_DIR
rm -rf $DERIVED_DATA_PATH
rm -f *.dmg

# 创建构建目录
mkdir -p $BUILD_DIR

# 构建应用
echo -e "${BLUE}🔨 构建 Release 版本...${NC}"
xcodebuild \
  -project "${PROJECT_NAME}.xcodeproj" \
  -scheme "$SCHEME_NAME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED_DATA_PATH" \
  -archivePath "$BUILD_DIR/${PROJECT_NAME}.xcarchive" \
  archive

if [ $? -ne 0 ]; then
  echo -e "${RED}❌ 构建失败${NC}"
  exit 1
fi

# 导出应用
echo -e "${BLUE}📦 导出应用...${NC}"
xcodebuild \
  -archivePath "$BUILD_DIR/${PROJECT_NAME}.xcarchive" \
  -exportArchive \
  -exportPath "$BUILD_DIR" \
  -exportOptionsPlist exportOptions.plist

if [ $? -ne 0 ]; then
  echo -e "${RED}❌ 导出失败${NC}"
  exit 1
fi

# 检查应用是否存在
if [ ! -d "$BUILD_DIR/$APP_NAME" ]; then
  echo -e "${RED}❌ 应用文件不存在: $BUILD_DIR/$APP_NAME${NC}"
  exit 1
fi

# 创建DMG
echo -e "${BLUE}💿 创建 DMG 文件...${NC}"

# 创建临时挂载点
TMP_DMG_NAME="tmp_${DMG_NAME}.dmg"
VOLUME_NAME="FastCurrency"

# 创建空的DMG
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$BUILD_DIR" -ov -format UDZO "$TMP_DMG_NAME"

# 挂载DMG进行自定义
echo -e "${BLUE}🎨 自定义 DMG 外观...${NC}"
hdiutil attach "$TMP_DMG_NAME" -readwrite -mount required

# DMG挂载路径
DMG_MOUNT="/Volumes/$VOLUME_NAME"

# 等待挂载完成
sleep 2

# 创建应用程序链接
ln -s /Applications "$DMG_MOUNT/Applications"

# 设置DMG窗口属性（需要applescript）
osascript << EOF
tell application "Finder"
    tell disk "$VOLUME_NAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set the bounds of container window to {400, 100, 900, 400}
        set theViewOptions to the icon view options of container window
        set arrangement of theViewOptions to not arranged
        set icon size of theViewOptions to 128
        set background picture of theViewOptions to file ".background:background.png"
        make new alias file at container window to POSIX file "/Applications" with properties {name:"Applications"}
        set position of item "$APP_NAME" of container window to {150, 150}
        set position of item "Applications" of container window to {350, 150}
        update without registering applications
        delay 5
        close
    end tell
end tell
EOF

# 卸载DMG
hdiutil detach "$DMG_MOUNT"

# 转换为只读DMG
FINAL_DMG="${DMG_NAME}_v${VERSION}.dmg"
hdiutil convert "$TMP_DMG_NAME" -format UDZO -o "$FINAL_DMG"

# 清理临时文件
rm "$TMP_DMG_NAME"

echo -e "${GREEN}✅ DMG 创建成功: $FINAL_DMG${NC}"

# 显示文件信息
echo -e "${BLUE}📋 文件信息:${NC}"
ls -lh "$FINAL_DMG"

echo -e "${GREEN}🎉 构建完成！${NC}"
echo -e "${YELLOW}💡 下一步：${NC}"
echo -e "1. 上传 $FINAL_DMG 到 GitHub Release"
echo -e "2. 可选：代码签名应用以避免安全警告"
echo -e "3. 可选：公证应用以获得完整的macOS兼容性"
