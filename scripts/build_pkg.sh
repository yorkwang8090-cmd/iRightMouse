#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

echo "=========================================="
echo "🚀 开始制作 iRightMouse.pkg 安装包"
echo "=========================================="

# 1. 确保构建完整的 iRightMouse.app
echo "🔨 [1/3] 编译并组装 iRightMouse.app..."
"$PROJECT_DIR/scripts/build_full_bundle.sh"

APP_PATH="$PROJECT_DIR/build/iRightMouse.app"
PKG_OUTPUT="$PROJECT_DIR/build/iRightMouse.pkg"
PKG_SCRIPTS_DIR="$PROJECT_DIR/build/pkg_scripts"

if [ ! -d "$APP_PATH" ]; then
    echo "❌ 错误: 未找到构建产物 $APP_PATH"
    exit 1
fi

# 2. 读取版本号与 Identifier
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "1.0.0")
IDENTIFIER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP_PATH/Contents/Info.plist" 2>/dev/null || echo "com.york.iRightMouse")

echo "ℹ️  App Identifier: $IDENTIFIER"
echo "ℹ️  App Version: $VERSION"

# 3. 创建 postinstall 脚本（在安装到 /Applications 后自动注册应用与插件）
echo "📝 [2/3] 配置安装后自动注册脚本 (postinstall)..."
rm -rf "$PKG_SCRIPTS_DIR"
mkdir -p "$PKG_SCRIPTS_DIR"

cat << 'EOF' > "$PKG_SCRIPTS_DIR/postinstall"
#!/bin/bash
APP_PATH="/Applications/iRightMouse.app"
EXT_PATH="$APP_PATH/Contents/PlugIns/iRightMouseExtension.appex"

if [ -d "$APP_PATH" ]; then
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R -trusted "$APP_PATH" 2>/dev/null || true
fi

if [ -d "$EXT_PATH" ]; then
    pluginkit -a "$EXT_PATH" 2>/dev/null || true
    pluginkit -e use -i com.york.iRightMouse.FinderSync 2>/dev/null || true
fi

exit 0
EOF

chmod +x "$PKG_SCRIPTS_DIR/postinstall"

# 4. 使用 pkgbuild 构建安装包
echo "📦 [3/3] 生成 .pkg 安装包..."
rm -f "$PKG_OUTPUT"

pkgbuild \
    --component "$APP_PATH" \
    --install-location "/Applications" \
    --scripts "$PKG_SCRIPTS_DIR" \
    --identifier "$IDENTIFIER" \
    --version "$VERSION" \
    "$PKG_OUTPUT"

# 清理临时脚本目录
rm -rf "$PKG_SCRIPTS_DIR"

echo ""
echo "=========================================="
echo "✅ PKG 打包完成！"
echo "📦 产物路径: $PKG_OUTPUT"
echo "💡 提示: 双击 PKG 文件即可一键安装到 /Applications 并自动注册系统扩展"
echo "=========================================="
