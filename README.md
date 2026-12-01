# iRightMouse (macOS 超级右键)

一款轻量、高效且原生的 macOS 访达（Finder）右键功能增强扩展应用。旨在为 macOS 用户提供 Windows 级便捷的右键操作体验，如快速新建各类文件、常用终端/代码编辑器打开、路径复制、常用目录快速跳转等。

---

## 🌟 核心特性概览

- 📄 **新建文件 (New File)**
  - 在 Finder 空白区域或目录上右键，一键创建文本、Markdown、Word、Excel、PowerPoint、JSON、YAML 等文件。
  - 支持添加自定义文件模板。
- 💻 **快速打开终端/编辑器 (Open With Terminal / IDE)**
  - 在当前路径快速启动 Terminal、iTerm2、Warp，或在 VS Code、Cursor、Sublime、Xcode 等编辑器中打开项目。
- 📍 **快速复制路径 (Copy Path)**
  - 一键复制 POSIX 绝对路径、POSIX 路径（带转义/引号）、文件 URL、文件名。
- 📁 **常用目录与发送到 (Quick Jump / Send To)**
  - 一键快速跳转至预设常用目录，或将选中文件快速移动/复制到指定位置。
- 🛠️ **实用小工具 (Quick Utilities)**
  - 切换显示/隐藏文件（`.` 开头隐藏文件）。
  - 彻底删除文件（跳过废纸篓，带确认保护）。
- ⚙️ **现代化配置界面 (Settings UI)**
  - 采用 SwiftUI 开发，支持右键菜单项自由启用/禁用、拖拽排序、模板管理、自定义终端与编辑器配置。

---

## 🏗️ 技术架构

本项目基于苹果官方标准的 **Finder Sync Extension (`FIFinderSync`)** 框架开发，保证系统稳定、低功耗与 App Store 合规性。

```
+----------------------------------------------------------------+
|                     iRightMouse (Main App)                     |
|  - 设置中心 (SwiftUI)                                           |
|  - 状态栏托盘 (MenuBar Extra)                                   |
|  - 自定义模板管理器 (Template Manager)                         |
|  - 权限检测与开启向导 (Permission Guide)                         |
+-------------------------------+--------------------------------+
                                |
                   (App Group 共享容器 / Defaults)
                                |
+-------------------------------+--------------------------------+
|              iRightMouseExtension (Finder Sync)                |
|  - 继承 FIFinderSyncController 监听文件系统路径                  |
|  - 动态响应并构建右键上下文菜单 (menu(for: menuKind))            |
|  - 处理点击回调并执行文件系统操作 / 调用 NSWorkspace             |
+----------------------------------------------------------------+
```

---

## 📚 详细文档导航

我们已在 `docs/` 目录下准备了完整的产品规划与技术设计规范：

1. 📋 [产品需求规划书 (PRD)](docs/PRODUCT_REQUIREMENTS.md)：包含用户场景、功能清单、交互流程与菜单规格说明。
2. 🏛️ [技术架构与设计方案](docs/TECHNICAL_ARCHITECTURE.md)：包含 Finder Sync 插件原理、App Group 跨进程通信、工程结构与类设计。
3. 🚀 [开发计划与路线图 (Roadmap)](docs/ROADMAP.md)：包含阶段划分、任务拆解与里程碑规划。

---

## 🛠️ 开发与运行环境

- **操作系统**: macOS 13.0 (Ventura) 及以上
- **开发工具**: Xcode 15.0+ / Swift 5.9+
- **框架技术**: SwiftUI, AppKit, FinderSync, UniformTypeIdentifiers
