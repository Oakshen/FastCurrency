# FastCurrency GitHub Release 发布指南

## 📦 已构建的文件
- **DMG文件**: `FastCurrency_v2025.08.17.dmg` (526KB)
- **位置**: `/Users/oak/Documents/XcodeProjects/FastCurrency/`

## 🚀 发布到GitHub Release

### 1. 创建新的Release
在GitHub仓库页面：
1. 点击 **"Releases"** 标签
2. 点击 **"Create a new release"**
3. 填写以下信息：

**标签版本 (Tag version):**
```
v1.0.0
```

**发布标题 (Release title):**
```
FastCurrency v1.0.0 - 智能汇率转换器首发版本
```

### 2. 发布说明模板
```markdown
# 🚀 FastCurrency v1.0.0 - 首发版本

一个简洁高效的Mac菜单栏汇率转换应用，支持多种输入格式和智能货币识别。

## ✨ 主要功能

### 🔥 智能输入解析
- **无空格输入**: `100美元`、`500日元`、`200欧元`
- **传统格式**: `100 美元`、`500 日元`、`200 欧元`
- **货币符号**: `$100`、`¥500`、`€200`
- **货币代码**: `100USD`、`500JPY`、`200EUR`

### 🎨 现代化界面
- **菜单栏集成**: 轻量级菜单栏应用，不占用Dock空间
- **暗色模式**: 自动适配macOS系统主题
- **流畅动画**: 页面切换和菜单展开动画
- **国旗显示**: 转换结果卡片显示货币对应国旗

### ⚙️ 丰富设置
- **双语支持**: 中文/English 一键切换
- **本国货币**: 设置默认转换目标货币
- **监听货币**: 多选关注的货币类型
- **快捷键**: ⌘⇧C 全局快速呼出
- **自动聚焦**: 打开即可直接输入

### 🌐 实时汇率
- **准确数据**: 基于可靠的汇率API
- **离线备份**: 内置默认汇率，网络异常时仍可使用
- **智能缓存**: 减少网络请求，提升响应速度

## 💻 系统要求
- **操作系统**: macOS 12.4 或更新版本
- **架构**: Apple Silicon (M1/M2/M3) 或 Intel
- **网络**: 需要网络连接获取最新汇率

## 📦 安装方法
1. 下载 `FastCurrency_v2025.08.17.dmg`
2. 双击打开DMG文件
3. 将 `FastCurrency.app` 拖拽到 `Applications` 文件夹
4. 首次运行时，右键点击应用选择"打开"（绕过安全检查）

## 🎯 使用方法
1. **启动应用**: 在Applications文件夹中启动FastCurrency
2. **菜单栏图标**: 应用启动后会在菜单栏显示💰图标
3. **快速转换**: 点击图标或按⌘⇧C，输入金额和货币
4. **设置配置**: 点击⚙️进入设置，配置货币和语言偏好

## 🔧 支持的货币
- **主要货币**: 美元(USD)、人民币(CNY)、日元(JPY)、欧元(EUR)等
- **全球覆盖**: 支持30+种主流货币
- **实时更新**: 汇率数据每日更新

## 🆘 故障排除
- **网络权限**: 如遇网络错误，请检查应用的网络权限
- **安全警告**: 首次运行请右键"打开"绕过Gatekeeper
- **性能问题**: 重启应用或系统可解决偶发性问题

## 🙏 反馈与支持
- **Issues**: 在GitHub仓库提交问题反馈
- **功能建议**: 欢迎在Issues中提出新功能建议
- **Star支持**: 如果喜欢这个项目，请给个⭐️

---

**下载量统计**: ![GitHub Downloads](https://img.shields.io/github/downloads/yourusername/FastCurrency/total)
**最新版本**: ![GitHub Release](https://img.shields.io/github/v/release/yourusername/FastCurrency)
```

### 3. 上传文件
在"Attach binaries..."区域：
1. 拖拽或选择 `FastCurrency_v2025.08.17.dmg` 文件
2. 等待上传完成

### 4. 发布选项
- ✅ **Set as the latest release** (设为最新版本)
- ✅ **Create a discussion for this release** (可选，创建讨论)
- ❌ **Set as a pre-release** (正式版本不勾选)

### 5. 点击 "Publish release"

## 🔍 验证发布
发布后验证以下内容：
- [ ] Release页面正常显示
- [ ] DMG文件可以正常下载
- [ ] 下载的DMG能正常打开和安装
- [ ] 安装后的应用能正常运行

## 📈 后续维护

### 版本号规则
- **主版本**: 1.0.0 → 2.0.0 (重大功能更新)
- **次版本**: 1.0.0 → 1.1.0 (新功能)
- **修订版**: 1.0.0 → 1.0.1 (Bug修复)

### 构建新版本
```bash
# 更新版本后重新构建
./build_simple.sh

# 构建完成后会生成新的DMG文件
# 文件名: FastCurrency_v{日期}.dmg
```

## 🔐 代码签名 (可选)
为了避免用户遇到安全警告，建议进行代码签名：

```bash
# 1. 获取Apple Developer账号
# 2. 创建Developer ID Application证书
# 3. 修改构建脚本添加签名
codesign --force --sign "Developer ID Application: Your Name" FastCurrency.app
```

## 📋 发布检查清单
- [ ] 代码已提交并推送到main分支
- [ ] 版本号已更新
- [ ] 构建成功生成DMG
- [ ] 本地测试DMG安装和运行
- [ ] 准备好Release说明
- [ ] 创建GitHub Release
- [ ] 上传DMG文件
- [ ] 发布并验证下载
