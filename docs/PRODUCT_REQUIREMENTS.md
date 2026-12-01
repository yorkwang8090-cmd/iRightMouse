# 产品需求规划书 (PRD) - macOS 超级右键 (iRightMouse)

## 1. 概述与背景

### 1.1 背景
在 macOS 系统中，原生 Finder（访达）的右键上下文菜单相对克制，缺少诸多高频实用功能（如空白处新建文本/Office文件、复制完整绝对路径、在指定终端或代码编辑器中快速打开当前目录等）。Windows 转向 macOS 的用户以及众多开发者、办公人群对更高效的右键菜单扩展有强烈需求。

### 1.2 目标
开发一款轻量级、原生交互体验佳、无多余捆绑、高性能且低资源占用的 macOS 超级右键工具。

---

## 2. 用户角色与典型场景

| 用户类型 | 典型使用场景 | 核心痛点与需求 |
|---|---|---|
| **普通办公用户** | 日常文档编辑、文件整理、邮件归档 | 需要在文件夹空白处快速新建 Word、Excel、PPT、Markdown 等文档；需要快速将文件归类至“下载/文稿/归档”目录。 |
| **软件开发/运维** | 代码仓库浏览、项目调试、命令行操作 | 需要在当前项目路径一键唤起 Terminal、iTerm2、VS Code、Cursor；需要快速复制绝对文件路径给脚本使用；需要查看/切换隐藏文件。 |
| **学生与科研人员** | 论文撰写、数据处理、实验记录 | 快速新建 Markdown/TXT/LaTeX 笔记，计算文件 Hash 校验完整性，快速整理参考文献资料。 |

---

## 3. 功能需求规格说明

### 3.1 新建文件模块 (New File)
- **触发条件**：在 Finder 文件夹内部空白处右键，或在某个文件夹图标上右键。
- **功能细节**：
  - 子菜单展示预置文件格式列表（带对应应用图标）：
    - 纯文本文件 (`.txt`)
    - Markdown 笔记 (`.md`)
    - Word 文档 (`.docx`)
    - Excel 工作表 (`.xlsx`)
    - PowerPoint 演示文稿 (`.pptx`)
    - JSON 配置文件 (`.json`)
    - Shell 脚本 (`.sh`)
    - 自定义扩展名模板
  - **命名与重名保护机制**：
    - 默认命名规则：`新建文本文件.txt` / `新建文稿.docx`。
    - 重名自动递增处理：若已存在同名文件，自动追加数字后缀，如 `新建文本文件 2.txt`，防止覆盖。
  - **自定义模板管理**：
    - 用户可以在主应用设置中，将任意格式文件（如带公司抬头信纸的 Word 模板、固定格式的周报 Markdown）拖入模板库，右键即可直接基于该模板生成新文件。

### 3.2 在常用工具中打开 (Open In Terminal / Editor)
- **触发条件**：在 Finder 空白处（当前目录），或选中某文件夹/文件时右键。
- **功能细节**：
  - **终端工具**：
    - 原生 Terminal (`/System/Applications/Utilities/Terminal.app`)
    - iTerm2 (`/Applications/iTerm.app`)
    - Warp (`/Applications/Warp.app`)
    - Alacritty / Kitty
    - 动作行为：打开对应终端并自动 `cd <目标路径>`。
  - **开发与文本编辑器**：
    - Visual Studio Code (`Visual Studio Code.app`)
    - Cursor (`Cursor.app`)
    - Sublime Text (`Sublime Text.app`)
    - Xcode (`Xcode.app`)
    - JetBrains 系列 (IntelliJ IDEA, WebStorm, PyCharm 等)
    - 动作行为：调用目标编辑器打开当前文件夹或目标文件。

### 3.3 路径与文件信息快速复制 (Copy Path & Info)
- **触发条件**：选中一个或多个文件/文件夹时右键。
- **功能细节**：
  - **复制 POSIX 路径**：如 `/Users/york/Projects/MyApp/main.swift`。
  - **复制转义/引号路径**：针对带空格的路径自动转义或加双引号（如 `"/Users/york/My Documents/file.txt"`），方便在终端中粘贴运行。
  - **复制文件 URL**：如 `file:///Users/york/...`。
  - **复制文件名 / 扩展名**。
  - **复制文件 Hash / MD5 / SHA256**（选中单文件时）。

### 3.4 常用目录与快捷移动 (Quick Jump & Send To)
- **功能细节**：
  - **常用目录跳转 (Quick Jump)**：点击菜单项，直接在 Finder 新窗口或当前窗口打开该目录（如下载、桌面、文稿、自定义项目目录）。
  - **发送到 / 移动到 (Send To / Move To)**：将当前选中的文件一键复制或移动到预设的常用目录。

### 3.5 实用系统辅助工具 (Quick Utilities)
- **切换隐藏文件可见性 (Toggle Hidden Files)**：一键执行全局隐藏文件显示/隐藏切换（无需打开终端运行 `defaults write com.apple.Finder AppleShowAllFiles`）。
- **彻底删除 (Delete Immediately)**：绕过废纸篓直接删除（执行前弹窗二次确认）。
- **剪切与粘贴 (Cut & Paste)**：解决 macOS 原生 Cmd+C 复制后需按 Cmd+Option+V 移动的痛点，右键提供明确的“剪切”与“粘贴到此处”。

---

## 4. 偏好设置与交互体验 (Settings UI)

### 4.1 设置中心功能模块
1. **菜单项总览与排序**：
   - 树形/列表展示所有右键菜单功能。
   - 提供开关（启用/禁用特定项）。
   - 支持拖拽调整菜单项上下显示顺序及一级/二级菜单折叠展示模式。
2. **模板文件管理**：
   - 列表展示当前所有可用模板（图标、名称、扩展名、文件大小）。
   - 提供“添加模板”（支持文件选择器与拖拽导入）、“在访达中定位模板目录”、“删除模板”。
3. **常用目录与应用配置**：
   - 添加/删除常用路径目录。
   - 自动检测并列出本机已安装的终端与代码编辑器，允许用户勾选需要显示在右键的 App。
4. **权限引导与状态检测**：
   - 实时检测 Finder Sync 扩展的启用状态。
   - 未启用时提供清晰图文指引与一键跳转按钮（直接跳转至系统“扩展”设置面板）。

---

## 5. 非功能性需求

1. **性能与响应速度**：
   - 右键菜单弹出延迟必须低于 50ms，严禁在菜单构建阶段执行耗时 I/O 或阻塞主线程。
   - 内存占用极低（Extension 进程常驻内存控制在 15MB 以内）。
2. **系统兼容性**：
   - 适配 macOS 13.0+（Ventura、Sonoma、Sequoia 及后续版本）。
   - 适配 Apple Silicon (M系列芯片) 与 Intel x86 芯片（Universal Binary）。
   - 完美适配 macOS 深色模式 (Dark Mode) 与浅色模式。
3. **安全性与权限**：
   - 遵循 macOS 沙盒规范与 App Group 机制。
   - 敏感操作（如彻底删除）必须拥有明确确认机制与防误触设计。
