#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

echo "=========================================="
echo "🚀 开始构建完整的 iRightMouse.app (包含访达扩展 PlugIn 与 Frameworks)"
echo "=========================================="

# 清理旧构建
rm -rf "$PROJECT_DIR/build"

# 1. 编译主程序 (SwiftPM)
echo "🔨 [1/6] 编译 iRightMouseApp 与 iRightMouseCore..."
BIN_DIR=$(swift build -c release --show-bin-path)

# 2. 使用 xcodebuild 编译 FinderSync 扩展与 Core Framework
echo "🔨 [2/6] 使用 Xcode 编译 Core Framework 与 Finder Sync 扩展..."
xcodebuild build \
    -project "$PROJECT_DIR/iRightMouse.xcodeproj" \
    -target iRightMouseExtension \
    -configuration Release \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO \
    DEVELOPMENT_TEAM="" \
    GENERATE_INFOPLIST_FILE=YES \
    PRODUCT_BUNDLE_IDENTIFIER=com.york.iRightMouse.FinderSync \
    DYLIB_INSTALL_NAME_BASE="@rpath" \
    SYMROOT="$PROJECT_DIR/build" \
    OBJROOT="$PROJECT_DIR/build/Intermediates" \
    CLANG_MODULE_CACHE_PATH="$PROJECT_DIR/build/ModuleCache" \
    SWIFT_MODULE_CACHE_PATH="$PROJECT_DIR/build/ModuleCache" \
    2>&1 | grep -E "(BUILD|error:|warning:)" || true

# 3. 组装 .app 包
echo "📦 [3/6] 组装 iRightMouse.app 包..."
APP_DIR="$PROJECT_DIR/build/iRightMouse.app"
PLUGINS_DIR="$APP_DIR/Contents/PlugIns"
FRAMEWORKS_DIR="$APP_DIR/Contents/Frameworks"

mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"
mkdir -p "$PLUGINS_DIR"
mkdir -p "$FRAMEWORKS_DIR"

cp "$BIN_DIR/iRightMouseApp" "$APP_DIR/Contents/MacOS/iRightMouseApp"
cp "$PROJECT_DIR/iRightMouseApp/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$PROJECT_DIR/iRightMouseApp/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
echo -n "APPL????" > "$APP_DIR/Contents/PkgInfo"

# 嵌入 iRightMouseCore.framework 到主 App
cp -R "$PROJECT_DIR/build/Release/iRightMouseCore.framework" "$FRAMEWORKS_DIR/iRightMouseCore.framework"
install_name_tool -id "@rpath/iRightMouseCore.framework/Versions/A/iRightMouseCore" \
    "$FRAMEWORKS_DIR/iRightMouseCore.framework/Versions/A/iRightMouseCore" 2>/dev/null || true

# 复制 xcodebuild 产出的 .appex (已包含正确的 NSExtensionMain 入口)
cp -R "$PROJECT_DIR/build/Release/iRightMouseExtension.appex" "$PLUGINS_DIR/iRightMouseExtension.appex"

EXT_DIR="$PLUGINS_DIR/iRightMouseExtension.appex"
EXT_FRAMEWORKS_DIR="$EXT_DIR/Contents/Frameworks"
EXT_BIN="$EXT_DIR/Contents/MacOS/iRightMouseExtension"

# 关键：将 Framework 同时直接嵌入到 Extension 内部，彻底杜绝 dyld 层级寻址失败
mkdir -p "$EXT_FRAMEWORKS_DIR"
cp -R "$PROJECT_DIR/build/Release/iRightMouseCore.framework" "$EXT_FRAMEWORKS_DIR/iRightMouseCore.framework"
install_name_tool -id "@rpath/iRightMouseCore.framework/Versions/A/iRightMouseCore" \
    "$EXT_FRAMEWORKS_DIR/iRightMouseCore.framework/Versions/A/iRightMouseCore" 2>/dev/null || true

install_name_tool -change "/Library/Frameworks/iRightMouseCore.framework/Versions/A/iRightMouseCore" \
    "@rpath/iRightMouseCore.framework/Versions/A/iRightMouseCore" "$EXT_BIN" 2>/dev/null || true

install_name_tool -add_rpath "@executable_path/../Frameworks" "$EXT_BIN" 2>/dev/null || true
install_name_tool -add_rpath "@executable_path/../../../../Frameworks" "$EXT_BIN" 2>/dev/null || true

# 确保 Info.plist 中 NSExtensionPrincipalClass 正确
plutil -replace NSExtension.NSExtensionPrincipalClass \
    -string "iRightMouseExtension.FinderSync" \
    "$EXT_DIR/Contents/Info.plist"

# 4. 代码签名 (自底向上签名)
echo "🔏 [4/6] 进行代码签名..."
codesign --force --sign - "$FRAMEWORKS_DIR/iRightMouseCore.framework"
codesign --force --sign - "$EXT_FRAMEWORKS_DIR/iRightMouseCore.framework"
codesign --force --sign - --entitlements "$PROJECT_DIR/iRightMouseExtension/iRightMouseExtension.entitlements" "$EXT_DIR"
codesign --force --sign - --entitlements "$PROJECT_DIR/iRightMouseApp/iRightMouseApp.entitlements" "$APP_DIR"

# 5. 安装到 /Applications 并注册
echo "📦 [5/6] 部署到 /Applications 并注册系统扩展..."
if [ -d "/Applications/iRightMouse.app" ]; then
    pluginkit -r "/Applications/iRightMouse.app/Contents/PlugIns/iRightMouseExtension.appex" 2>/dev/null || true
    rm -rf "/Applications/iRightMouse.app"
fi
cp -R "$APP_DIR" /Applications/iRightMouse.app

/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R -trusted /Applications/iRightMouse.app
pluginkit -a /Applications/iRightMouse.app/Contents/PlugIns/iRightMouseExtension.appex
pluginkit -e use -i com.york.iRightMouse.FinderSync

echo ""
echo "=========================================="
echo "✅ 构建完成！"
echo "📦 应用: /Applications/iRightMouse.app"
echo "🔌 扩展入口: NSExtensionMain"
echo "📚 嵌入 Framework: iRightMouseCore.framework"
echo "=========================================="
