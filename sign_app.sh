#!/bin/bash

# FastCurrency 代码签名脚本 (可选)
# 需要Apple Developer账号和证书

set -e

echo "🔐 FastCurrency 代码签名工具"
echo "============================="

# 检查是否有开发者证书
CERTIFICATES=$(security find-identity -v -p codesigning | grep "Developer ID Application" | head -1)

if [ -z "$CERTIFICATES" ]; then
    echo "⚠️  未找到Developer ID Application证书"
    echo ""
    echo "📋 要进行代码签名，您需要:"
    echo "1. Apple Developer 账号 (99美元/年)"
    echo "2. 在Keychain中安装 Developer ID Application 证书"
    echo "3. 在Keychain中安装 Developer ID Installer 证书"
    echo ""
    echo "🔗 获取证书:"
    echo "- 访问: https://developer.apple.com/account/resources/certificates"
    echo "- 创建: Developer ID Application 证书"
    echo "- 下载并双击安装到Keychain"
    echo ""
    echo "💡 暂时可以跳过代码签名，用户需要右键'打开'应用"
    exit 1
fi

echo "✅ 找到开发者证书:"
echo "$CERTIFICATES"

# 获取证书名称
CERT_NAME=$(echo "$CERTIFICATES" | sed -n 's/.*"\(.*\)".*/\1/p')
echo ""
echo "🔑 将使用证书: $CERT_NAME"

# 确认签名
read -p "确认进行代码签名? (y/N): " CONFIRM
if [[ $CONFIRM != [yY] ]]; then
    echo "❌ 签名已取消"
    exit 1
fi

# 查找应用文件
BUILT_APP=$(find ~/Library/Developer/Xcode/DerivedData -name "FastCurrency.app" -path "*/Products/Release/*" | head -1)

if [ -z "$BUILT_APP" ]; then
    echo "❌ 找不到构建的应用文件"
    echo "请先运行: ./build_simple.sh"
    exit 1
fi

echo "📱 找到应用: $BUILT_APP"

# 备份未签名的应用
BACKUP_APP="${BUILT_APP}_unsigned"
if [ ! -d "$BACKUP_APP" ]; then
    echo "💾 备份未签名版本..."
    cp -R "$BUILT_APP" "$BACKUP_APP"
fi

# 进行代码签名
echo "🔐 正在签名应用..."
codesign --force --sign "$CERT_NAME" --options runtime "$BUILT_APP"

if [ $? -eq 0 ]; then
    echo "✅ 代码签名成功!"
    
    # 验证签名
    echo "🔍 验证签名..."
    codesign -vvv "$BUILT_APP"
    
    if [ $? -eq 0 ]; then
        echo "✅ 签名验证成功!"
        
        # 重新构建DMG
        echo "📦 重新构建已签名的DMG..."
        BUILD_DIR="Release"
        VERSION=$(date +"%Y.%m.%d")
        DMG_NAME="FastCurrency_v${VERSION}_signed.dmg"
        
        rm -rf "$BUILD_DIR"
        mkdir -p "$BUILD_DIR"
        cp -R "$BUILT_APP" "$BUILD_DIR/"
        
        hdiutil create -volname "FastCurrency" -srcfolder "$BUILD_DIR" -ov -format UDZO "$DMG_NAME"
        
        echo "✅ 已签名DMG创建完成: $DMG_NAME"
        echo "📋 文件信息:"
        ls -lh "$DMG_NAME"
        
    else
        echo "❌ 签名验证失败"
        exit 1
    fi
else
    echo "❌ 代码签名失败"
    exit 1
fi

echo ""
echo "🎉 代码签名完成!"
echo ""
echo "💡 优势:"
echo "- 用户可以直接双击打开，无需右键"
echo "- 避免 'unidentified developer' 警告"
echo "- 提升用户信任度"
echo ""
echo "📦 输出文件:"
echo "- 已签名应用: $BUILT_APP"
echo "- 已签名DMG: $DMG_NAME"
echo "- 原始备份: $BACKUP_APP"
