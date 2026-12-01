import Foundation

/// 右键菜单功能类型
public enum MenuItemType: String, Codable, CaseIterable, Sendable {
    case newFileSubmenu         // 新建文件子菜单
    case openInTerminal         // 在终端中打开
    case openInEditor           // 在代码编辑器中打开
    case copyPath               // 复制绝对路径 (POSIX)
    case copyPathQuoted         // 复制带引号转义路径
    case copyPathURL            // 复制文件 URL
    case copyFileName           // 复制文件名
    case quickJumpSubmenu       // 常用目录快速跳转
    case sendToSubmenu          // 发送到 / 移动到常用目录
    case copyToSubmenu          // 复制到常用目录
    case toggleHiddenFiles      // 切换显示/隐藏隐藏文件
    case deleteImmediately      // 彻底删除 (跳过废纸篓)
    case separator              // 分割线
    
    /// 默认展示标题
    public var defaultTitle: String {
        switch self {
        case .newFileSubmenu:
            return "新建文件"
        case .openInTerminal:
            return "在终端中打开"
        case .openInEditor:
            return "在编辑器中打开"
        case .copyPath:
            return "复制文件绝对路径"
        case .copyPathQuoted:
            return "复制转义路径 (Shell)"
        case .copyPathURL:
            return "复制文件 URL"
        case .copyFileName:
            return "复制文件名"
        case .quickJumpSubmenu:
            return "快速访问常用目录"
        case .sendToSubmenu:
            return "移动到..."
        case .copyToSubmenu:
            return "复制到..."
        case .toggleHiddenFiles:
            return "切换显示/隐藏文件"
        case .deleteImmediately:
            return "彻底删除"
        case .separator:
            return "分割线"
        }
    }
    
    /// SF Symbols 图标名称
    public var defaultSystemImage: String {
        switch self {
        case .newFileSubmenu:
            return "doc.badge.plus"
        case .openInTerminal:
            return "terminal"
        case .openInEditor:
            return "chevron.left.forwardslash.chevron.right"
        case .copyPath:
            return "doc.on.clipboard"
        case .copyPathQuoted:
            return "character.textbox"
        case .copyPathURL:
            return "link"
        case .copyFileName:
            return "character.cursor.ibeam"
        case .quickJumpSubmenu:
            return "arrow.triangle.turn.up.right.diamond"
        case .sendToSubmenu:
            return "arrow.right.doc.on.clipboard"
        case .copyToSubmenu:
            return "doc.on.doc"
        case .toggleHiddenFiles:
            return "eye.slash"
        case .deleteImmediately:
            return "trash.slash"
        case .separator:
            return "minus"
        }
    }
}

/// 菜单项配置模型
public struct MenuItemConfig: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var type: MenuItemType
    public var customTitle: String?
    public var systemImage: String
    public var isEnabled: Bool
    public var orderIndex: Int
    public var showOnContainer: Bool  // 是否在文件夹空白处显示
    public var showOnItems: Bool      // 是否在选中具体文件时显示
    
    public var displayTitle: String {
        return customTitle?.isEmpty == false ? customTitle! : type.defaultTitle
    }
    
    public init(
        id: String = UUID().uuidString,
        type: MenuItemType,
        customTitle: String? = nil,
        systemImage: String? = nil,
        isEnabled: Bool = true,
        orderIndex: Int = 0,
        showOnContainer: Bool = true,
        showOnItems: Bool = true
    ) {
        self.id = id
        self.type = type
        self.customTitle = customTitle
        self.systemImage = systemImage ?? type.defaultSystemImage
        self.isEnabled = isEnabled
        self.orderIndex = orderIndex
        self.showOnContainer = showOnContainer
        self.showOnItems = showOnItems
    }
    
    /// 默认菜单项列表
    public static var defaultList: [MenuItemConfig] {
        return [
            MenuItemConfig(type: .newFileSubmenu, orderIndex: 0, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .separator, isEnabled: false, orderIndex: 1, showOnContainer: true, showOnItems: false),
            MenuItemConfig(type: .openInTerminal, orderIndex: 2, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .openInEditor, orderIndex: 3, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .separator, isEnabled: false, orderIndex: 4, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .copyPath, orderIndex: 5, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .copyPathQuoted, orderIndex: 6, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .copyFileName, orderIndex: 7, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .separator, isEnabled: false, orderIndex: 8, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .quickJumpSubmenu, orderIndex: 9, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .sendToSubmenu, orderIndex: 10, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .copyToSubmenu, orderIndex: 11, showOnContainer: false, showOnItems: true),
            MenuItemConfig(type: .separator, isEnabled: false, orderIndex: 12, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .toggleHiddenFiles, orderIndex: 13, showOnContainer: true, showOnItems: true),
            MenuItemConfig(type: .deleteImmediately, orderIndex: 14, showOnContainer: false, showOnItems: true)
        ]
    }
}
