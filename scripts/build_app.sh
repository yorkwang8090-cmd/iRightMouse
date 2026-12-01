#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

echo "📦 正在构建完整 App（包含 Finder Sync 扩展）..."
exec "$PROJECT_DIR/scripts/build_full_bundle.sh"
