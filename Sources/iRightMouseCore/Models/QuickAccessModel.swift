import Foundation

/// 常用目录数据模型
public struct QuickPathItem: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var path: String
    public var systemImage: String
    public var isEnabled: Bool
    public var orderIndex: Int
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        path: String,
        systemImage: String = "folder",
        isEnabled: Bool = true,
        orderIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.systemImage = systemImage
        self.isEnabled = isEnabled
        self.orderIndex = orderIndex
    }
    
    /// 获取真实 URL
    public var url: URL {
        if path.hasPrefix("~") {
            let expanded = NSString(string: path).expandingTildeInPath
            return URL(fileURLWithPath: expanded)
        }
        return URL(fileURLWithPath: path)
    }
    
    /// 系统预置常用目录
    public static var defaultQuickPaths: [QuickPathItem] {
        let home = NSHomeDirectory()
        return [
            QuickPathItem(
                name: "桌面",
                path: (home as NSString).appendingPathComponent("Desktop"),
                systemImage: "menubar.dock.rectangle",
                orderIndex: 0
            ),
            QuickPathItem(
                name: "下载",
                path: (home as NSString).appendingPathComponent("Downloads"),
                systemImage: "arrow.down.circle",
                orderIndex: 1
            ),
            QuickPathItem(
                name: "文稿",
                path: (home as NSString).appendingPathComponent("Documents"),
                systemImage: "doc.text",
                orderIndex: 2
            ),
            QuickPathItem(
                name: "个人主目录",
                path: home,
                systemImage: "house",
                orderIndex: 3
            )
        ]
    }
}

/// 支持的应用分类
public enum AppCategory: String, Codable, CaseIterable, Sendable {
    case terminal = "终端工具"
    case editor = "代码/文本编辑器"
}

/// 常用打开应用模型 (Terminal / IDE)
public struct AppInfoItem: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var bundleIdentifier: String
    public var defaultAppPath: String
    public var category: AppCategory
    public var isEnabled: Bool
    public var isDefault: Bool
    public var orderIndex: Int
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        bundleIdentifier: String,
        defaultAppPath: String,
        category: AppCategory,
        isEnabled: Bool = true,
        isDefault: Bool = false,
        orderIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.defaultAppPath = defaultAppPath
        self.category = category
        self.isEnabled = isEnabled
        self.isDefault = isDefault
        self.orderIndex = orderIndex
    }
    
    /// 预置支持的终端列表
    public static var defaultTerminals: [AppInfoItem] {
        return [
            AppInfoItem(
                name: "终端 (Terminal)",
                bundleIdentifier: "com.apple.Terminal",
                defaultAppPath: "/System/Applications/Utilities/Terminal.app",
                category: .terminal,
                isEnabled: true,
                isDefault: true,
                orderIndex: 0
            ),
            AppInfoItem(
                name: "iTerm2",
                bundleIdentifier: "com.googlecode.iterm2",
                defaultAppPath: "/Applications/iTerm.app",
                category: .terminal,
                isEnabled: true,
                isDefault: false,
                orderIndex: 1
            ),
            AppInfoItem(
                name: "Warp",
                bundleIdentifier: "dev.warp.Warp-Stable",
                defaultAppPath: "/Applications/Warp.app",
                category: .terminal,
                isEnabled: true,
                isDefault: false,
                orderIndex: 2
            ),
            AppInfoItem(
                name: "Alacritty",
                bundleIdentifier: "org.alacritty",
                defaultAppPath: "/Applications/Alacritty.app",
                category: .terminal,
                isEnabled: false,
                isDefault: false,
                orderIndex: 3
            )
        ]
    }
    
    /// 预置支持的代码编辑器列表
    public static var defaultEditors: [AppInfoItem] {
        return [
            AppInfoItem(
                name: "Visual Studio Code",
                bundleIdentifier: "com.microsoft.VSCode",
                defaultAppPath: "/Applications/Visual Studio Code.app",
                category: .editor,
                isEnabled: true,
                isDefault: true,
                orderIndex: 0
            ),
            AppInfoItem(
                name: "Cursor",
                bundleIdentifier: "com.todesktop.230313mzl4w4u92",
                defaultAppPath: "/Applications/Cursor.app",
                category: .editor,
                isEnabled: true,
                isDefault: false,
                orderIndex: 1
            ),
            AppInfoItem(
                name: "Xcode",
                bundleIdentifier: "com.apple.dt.Xcode",
                defaultAppPath: "/Applications/Xcode.app",
                category: .editor,
                isEnabled: true,
                isDefault: false,
                orderIndex: 2
            ),
            AppInfoItem(
                name: "Sublime Text",
                bundleIdentifier: "com.sublimetext.4",
                defaultAppPath: "/Applications/Sublime Text.app",
                category: .editor,
                isEnabled: true,
                isDefault: false,
                orderIndex: 3
            ),
            AppInfoItem(
                name: "IntelliJ IDEA",
                bundleIdentifier: "com.jetbrains.intellij",
                defaultAppPath: "/Applications/IntelliJ IDEA.app",
                category: .editor,
                isEnabled: false,
                isDefault: false,
                orderIndex: 4
            )
        ]
    }
}
