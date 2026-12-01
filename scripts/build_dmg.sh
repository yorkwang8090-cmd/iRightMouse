#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

echo "=========================================="
echo "🚀 开始制作 iRightMouse.dmg 安装镜像包"
echo "=========================================="

# 1. 确保构建完整的 iRightMouse.app
echo "🔨 [1/3] 编译并组装 iRightMouse.app..."
"$PROJECT_DIR/scripts/build_full_bundle.sh"

APP_PATH="$PROJECT_DIR/build/iRightMouse.app"
DMG_STAGING="$PROJECT_DIR/build/dmg_staging"
DMG_OUTPUT="$PROJECT_DIR/build/iRightMouse.dmg"

if [ ! -d "$APP_PATH" ]; then
    echo "❌ 错误: 未找到构建产物 $APP_PATH"
    exit 1
fi

# 2. 准备 DMG 内容结构（包含 App 和 Applications 快捷方式）
echo "📦 [2/3] 组织 DMG 文件结构与快捷方式..."
rm -rf "$DMG_STAGING" "$DMG_OUTPUT"
mkdir -p "$DMG_STAGING"

cp -R "$APP_PATH" "$DMG_STAGING/iRightMouse.app"
ln -s /Applications "$DMG_STAGING/Applications"

# 3. 使用 hdiutil 生成压缩 DMG
echo "💿 [3/3] 生成 UDZO 压缩格式 DMG 镜像..."
hdiutil create \
    -volname "iRightMouse" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    "$DMG_OUTPUT"

# 清理临时 staging 目录
rm -rf "$DMG_STAGING"

echo ""
echo "=========================================="
echo "✅ DMG 打包完成！"
echo "📦 产物路径: $DMG_OUTPUT"
echo "💡 提示: 双击 DMG 后，可直接将 iRightMouse 拖入 Applications 目录完成安装"
echo "=========================================="
