#!/bin/bash

# FastCurrency 一键发布脚本
# 自动构建、标签、推送

set -e

echo "🚀 FastCurrency 一键发布工具"
echo "================================"

# 获取当前版本
CURRENT_VERSION=$(date +"%Y.%m.%d")
read -p "请输入版本号 (默认: v1.0.0): " VERSION
VERSION=${VERSION:-v1.0.0}

echo ""
echo "📋 发布信息:"
echo "版本号: $VERSION"
echo "构建日期: $CURRENT_VERSION"
echo ""

# 确认发布
read -p "确认发布? (y/N): " CONFIRM
if [[ $CONFIRM != [yY] ]]; then
    echo "❌ 发布已取消"
    exit 1
fi

echo ""
echo "🔨 开始构建..."

# 构建DMG
./build_simple.sh

if [ $? -ne 0 ]; then
    echo "❌ 构建失败"
    exit 1
fi

DMG_FILE="FastCurrency_v${CURRENT_VERSION}.dmg"

if [ ! -f "$DMG_FILE" ]; then
    echo "❌ DMG文件不存在: $DMG_FILE"
    exit 1
fi

echo "✅ 构建完成: $DMG_FILE"

# 提交当前更改
echo ""
echo "📝 提交代码..."
git add .
git commit -m "Release $VERSION

- 版本号: $VERSION
- 构建日期: $CURRENT_VERSION
- 文件: $DMG_FILE
- 大小: $(ls -lh "$DMG_FILE" | awk '{print $5}')"

# 创建标签
echo "🏷️ 创建标签..."
git tag -a "$VERSION" -m "FastCurrency $VERSION Release

🚀 主要功能:
- 智能输入解析 (支持100美元等无空格格式)
- 现代化菜单栏界面
- 双语支持 (中文/English)
- 实时汇率转换
- 全局快捷键 ⌘⇧C

📦 构建信息:
- 文件: $DMG_FILE
- 大小: $(ls -lh "$DMG_FILE" | awk '{print $5}')
- 支持: macOS 12.4+"

# 推送到远程
echo "⬆️ 推送到GitHub..."
git push origin main
git push origin "$VERSION"

echo ""
echo "🎉 发布准备完成!"
echo ""
echo "📋 下一步操作:"
echo "1. 访问 GitHub 仓库的 Releases 页面"
echo "2. 点击 'Create a new release'"
echo "3. 选择标签: $VERSION"
echo "4. 上传文件: $DMG_FILE"
echo "5. 复制发布说明模板 (见 RELEASE_GUIDE.md)"
echo ""
echo "🔗 快速链接:"
echo "- GitHub: https://github.com/YOUR_USERNAME/FastCurrency/releases/new"
echo "- 文件位置: $(pwd)/$DMG_FILE"
echo "- 发布指南: $(pwd)/RELEASE_GUIDE.md"
