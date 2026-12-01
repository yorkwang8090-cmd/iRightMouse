# 技术架构与设计方案 - macOS 超级右键 (iRightMouse)

## 1. 架构总览

`iRightMouse` 采用基于 macOS 官方 **Finder Sync Extension** 的经典双进程/多 Target 架构。

```
+--------------------------------------------------------------------------------+
|                             iRightMouse.app (主程序)                           |
|                                                                                |
|  +---------------------------+  +--------------------------+  +-------------+  |
|  | SettingsView (SwiftUI UI) |  | MenuBarController (托盘) |  | Guide/Alert |  |
|  +---------------------------+  +--------------------------+  +-------------+  |
|                                                                                |
|  +--------------------------------------------------------------------------+  |
|  |                       iRightMouseCore (共享逻辑框架)                       |  |
|  |  - ConfigManager (配置管理)          - TemplateManager (模板读写)          |  |
|  |  - ActionExecutor (文件与系统操作)     - ExtensionBridge (状态同步)          |  |
|  +--------------------------------------------------------------------------+  |
+---------------------------------------+----------------------------------------+
                                        |
                   (App Group 共享容器与 Defaults 存储)
                   App Group ID: group.com.york.iRightMouse
                                        |
+---------------------------------------+----------------------------------------+
|                   iRightMouseExtension.appex (Finder 扩展插件)                  |
|                                                                                |
|  +--------------------------------------------------------------------------+  |
|  | FinderSync (继承 FIFinderSyncController)                                 |  |
|  |  - directoryURLs: [URL(fileURLWithPath: "/")]                            |  |
|  |  - override func menu(for menuKind: FIFinderSyncMenuKind) -> NSMenu?     |  |
|  |  - 构造 Contextual Menu & 绑定 Action Target                               |  |
|  +--------------------------------------------------------------------------+  |
|                                                                                |
|  +--------------------------------------------------------------------------+  |
|  | 调用 iRightMouseCore 执行具体动作 (创建文件 / 复制路径 / 打开终端 / 移动文件) |  |
|  +--------------------------------------------------------------------------+  |
+--------------------------------------------------------------------------------+
```

---

## 2. 核心技术原理与机制

### 2.1 Finder 菜单注入原理 (`FIFinderSync`)
macOS Finder 不允许第三方应用直接注入 Hook 代码（受 System Integrity Protection 保护），官方提供的扩展机制为 `FinderSync` 框架：
1. **扩展声明**：扩展在 `Info.plist` 中声明 `NSExtensionPointIdentifier = com.apple.FinderSync`。
2. **监控目录**：在扩展启动时设置 `FIFinderSyncController.default().directoryURLs`。通过设置为根路径 `URL(fileURLWithPath: "/")`，可在用户访问的所有常规文件夹中接收右键通知。
3. **菜单动态生成**：
   - 当用户在 Finder 中右键触发时，系统回调 `menu(for: FIFinderSyncMenuKind)`。
   - `FIFinderSyncMenuKind` 分为三类：
     - `.contextualMenuForContainer`：在当前文件夹空白处右键。
     - `.contextualMenuForItems`：在选中的文件或文件夹图标上右键。
     - `.toolbarItemMenu`：在 Finder 工具栏图标上点击。
   - 在回调中，通过 `FIFinderSyncController.default().selectedItemURLs()` 获取选中项列表，通过 `FIFinderSyncController.default().targetedURL()` 获取当前容器目录。
   - 动态装配 `NSMenu` 并返回给 Finder 渲染。

### 2.2 跨进程数据通信与配置同步
主应用 (Main App) 与扩展插件 (Extension) 处于两个独立的进程中，沙盒隔离，通过 **App Groups** 机制进行共享：
1. **配置存储 (`UserDefaults`)**：
   - 标识符：`group.com.york.iRightMouse`
   - 使用 `UserDefaults(suiteName: "group.com.york.iRightMouse")` 读写菜单项开关、排序、自定义路径等 JSON 数据。
2. **模板文件容器 (`Shared Directory`)**：
   - 使用 `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.york.iRightMouse")` 获取共享目录。
   - 在该目录下创建 `Templates/` 文件夹，主 App 添加的自定义模板文件写入该目录，扩展插件在右键触发时读取该目录下列出的模板文件。
3. **即时通知 (`DistributedNotificationCenter` / `CFNotificationCenter`)**：
   - 当主 App 修改了配置后，向 `CFNotificationCenterGetDarwinNotifyCenter()` 发送配置变更广播通知。
   - 扩展插件监听广播，收到通知后在下一次菜单构建前重新加载内存中的配置缓存，实现免重启即时生效。

---

## 3. 详细类与模块设计

### 3.1 核心数据结构设计

```swift
// 菜单项类型定义
public enum MenuItemType: String, Codable, CaseIterable {
    case newFileGroup          // 新建文件子菜单
    case openInTerminal        // 在终端打开
    case openInEditor          // 在编辑器中打开
    case copyPath              // 复制路径
    case copyPathQuoted        // 复制转义路径
    case copyFileName          // 复制文件名
    case quickJumpGroup        // 常用目录跳转
    case sendToGroup           // 发送到/移动到
    case toggleHiddenFiles     // 显示/隐藏文件
    case deleteImmediately     // 彻底删除
    case customSeparator       // 分割线
}

// 菜单项配置模型
public struct MenuItemConfig: Codable, Identifiable {
    public var id: UUID
    public var type: MenuItemType
    public var title: String
    public var systemImage: String
    public var isEnabled: Bool
    public var orderIndex: Int
    public var isSubmenu: Bool
    public var showOnContainer: Bool  // 是否在空白处展示
    public var showOnItems: Bool      // 是否在选中文件时展示
}

// 模板文件模型
public struct TemplateModel: Codable, Identifiable {
    public var id: UUID
    public var fileName: String        // 如 "新建文档.docx"
    public var displayName: String     // 如 "Word 文档 (.docx)"
    public var fileExtension: String   // 如 "docx"
    public var iconName: String?       // 图标标识
    public var isBuiltIn: Bool         // 是否为系统内置模板
    public var isEnabled: Bool
}
```

### 3.2 动作执行器 (`ActionExecutor`)

`ActionExecutor` 封装所有具体的文件与系统交互操作：

```swift
public final class ActionExecutor {
    public static let shared = ActionExecutor()
    
    /// 新建文件并处理重名编号
    public func createNewFile(at directoryURL: URL, fromTemplate template: TemplateModel) -> URL?
    
    /// 在指定终端打开路径
    public func openInTerminal(bundleIdentifier: String?, directoryURL: URL)
    
    /// 在指定编辑器打开文件或目录
    public func openInEditor(appURL: URL, targetURLs: [URL])
    
    /// 复制路径至剪贴板 (POSIX / Quoted / URL)
    public func copyPathsToClipboard(_ urls: [URL], style: PathCopyStyle)
    
    /// 切换系统隐藏文件显示
    public func toggleHiddenFilesVisibility()
    
    /// 移动或复制文件到指定目录
    public func transferItems(_ urls: [URL], to destinationDir: URL, isMove: Bool) throws
}
```

---

## 4. 目录与工程结构

```
iRightMouse/
├── README.md
├── docs/                                 # 设计与规划文档
│   ├── PRODUCT_REQUIREMENTS.md
│   ├── TECHNICAL_ARCHITECTURE.md
│   └── ROADMAP.md
├── Package.swift (或 iRightMouse.xcodeproj)
├── Shared/                               # 跨 Target 共享库 (Core)
│   ├── Models/
│   │   ├── MenuItemConfig.swift
│   │   ├── TemplateModel.swift
│   │   └── QuickPathModel.swift
│   ├── Storage/
│   │   ├── ConfigStorage.swift
│   │   └── TemplateStorage.swift
│   ├── Actions/
│   │   ├── ActionExecutor.swift
│   │   ├── ClipboardHelper.swift
│   │   └── ShellHelper.swift
│   └── Constants/
│       └── AppGroupConstants.swift
├── iRightMouseApp/                       # 主配置程序 (Main App)
│   ├── App/
│   │   ├── iRightMouseApp.swift
│   │   └── AppDelegate.swift
│   ├── ViewModels/
│   │   ├── SettingsViewModel.swift
│   │   └── TemplateManagerViewModel.swift
│   ├── Views/
│   │   ├── MainSettingsView.swift
│   │   ├── MenuOrderConfigView.swift
│   │   ├── TemplateListView.swift
│   │   ├── QuickPathListView.swift
│   │   └── PermissionGuideSheet.swift
│   └── Resources/
│       ├── Assets.xcassets
│       └── BuiltInTemplates/             # 内置空文件模板 (docx, xlsx, pptx, md, txt, json)
└── iRightMouseExtension/                 # Finder Sync 扩展插件
    ├── FinderSync.swift                  # FIFinderSync 实现
    ├── Info.plist
    └── iRightMouseExtension.entitlements # 开启 App Groups 授权
```

---

## 5. 安全合规与性能保障

1. **零性能开销**：
   - 监听路径时不执行深层目录遍历。
   - `menu(for:)` 中仅根据已预加载的内存配置直接构造 `NSMenuItem`，绝对不发起磁盘重 I/O 或网络请求。
2. **沙盒与安全保障**：
   - 扩展 Target 启用 App Sandbox，申请所需的文件读取与 App Group 权限。
   - 对“彻底删除”等不可逆破坏性操作，必须在主进程弹窗请求确认，防止误操作。
