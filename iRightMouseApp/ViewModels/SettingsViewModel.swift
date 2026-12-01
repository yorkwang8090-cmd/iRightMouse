import AppKit
import FinderSync
import Foundation
import SwiftUI
import iRightMouseCore

@MainActor
public final class SettingsViewModel: ObservableObject {
    @Published public var menuItems: [MenuItemConfig] = []
    @Published public var templates: [TemplateModel] = []
    @Published public var quickPaths: [QuickPathItem] = []
    @Published public var terminalApps: [AppInfoItem] = []
    @Published public var editorApps: [AppInfoItem] = []
    
    @Published public var isExtensionEnabled: Bool = false
    @Published public var selectedTab: SettingsTab = .menuItems
    @Published public var statusMessage: String?
    
    public enum SettingsTab: String, CaseIterable, Identifiable {
        case menuItems = "菜单配置"
        case templates = "模板管理"
        case quickAccess = "常用路径与工具"
        case permission = "扩展权限指引"
        case about = "关于"
        
        public var id: String { rawValue }
        
        public var iconName: String {
            switch self {
            case .menuItems: return "list.bullet.rectangle"
            case .templates: return "doc.badge.plus"
            case .quickAccess: return "folder.badge.gearshape"
            case .permission: return "checkmark.shield"
            case .about: return "info.circle"
            }
        }
    }
    
    private let configStorage = ConfigStorage.shared
    private let templateStorage = TemplateStorage.shared
    
    public init() {
        loadAllConfigurations()
    }
    
    public func loadAllConfigurations() {
        self.menuItems = configStorage.loadMenuItems()
        self.templates = configStorage.loadTemplates()
        self.quickPaths = configStorage.loadQuickPaths()
        self.terminalApps = configStorage.loadTerminalApps()
        self.editorApps = configStorage.loadEditorApps()
        refreshExtensionStatus()
    }
    
    // MARK: - 菜单项操作
    
    public func toggleMenuItem(id: String) {
        if let index = menuItems.firstIndex(where: { $0.id == id }) {
            menuItems[index].isEnabled.toggle()
            saveMenuItems()
        }
    }
    
    public func moveMenuItem(from source: IndexSet, to destination: Int) {
        menuItems.move(fromOffsets: source, toOffset: destination)
        for index in 0..<menuItems.count {
            menuItems[index].orderIndex = index
        }
        saveMenuItems()
    }
    
    public func saveMenuItems() {
        configStorage.saveMenuItems(menuItems)
        showStatus("菜单配置已保存并同步")
    }
    
    // MARK: - 模板操作
    
    public func toggleTemplate(id: String) {
        if let index = templates.firstIndex(where: { $0.id == id }) {
            templates[index].isEnabled.toggle()
            saveTemplates()
        }
    }
    
    public func saveTemplates() {
        configStorage.saveTemplates(templates)
        showStatus("模板配置已保存并同步")
    }
    
    public func importCustomTemplate() {
        let openPanel = NSOpenPanel()
        openPanel.title = "选择模板文件"
        openPanel.prompt = "导入"
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = false
        openPanel.canChooseFiles = true
        
        if openPanel.runModal() == .OK, let url = openPanel.url {
            do {
                _ = try templateStorage.importCustomTemplate(from: url, displayName: url.deletingPathExtension().lastPathComponent)
                self.templates = configStorage.loadTemplates()
                showStatus("模板「\(url.lastPathComponent)」导入成功")
            } catch {
                showStatus("导入失败: \(error.localizedDescription)")
            }
        }
    }
    
    public func deleteTemplate(at offsets: IndexSet) {
        for index in offsets {
            let template = templates[index]
            try? templateStorage.deleteTemplate(template)
        }
        self.templates = configStorage.loadTemplates()
        showStatus("模板已删除")
    }
    
    public func openTemplatesDirectoryInFinder() {
        NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: AppConstants.templatesDirectoryURL.path)
    }
    
    // MARK: - 常用路径操作
    
    public func addQuickPath() {
        let openPanel = NSOpenPanel()
        openPanel.title = "选择常用文件夹"
        openPanel.prompt = "添加"
        openPanel.allowsMultipleSelection = false
        openPanel.canChooseDirectories = true
        openPanel.canChooseFiles = false
        
        if openPanel.runModal() == .OK, let url = openPanel.url {
            let newItem = QuickPathItem(
                name: url.lastPathComponent,
                path: url.path,
                orderIndex: quickPaths.count
            )
            quickPaths.append(newItem)
            configStorage.saveQuickPaths(quickPaths)
            showStatus("已添加常用目录「\(newItem.name)」")
        }
    }
    
    public func deleteQuickPath(at offsets: IndexSet) {
        quickPaths.remove(atOffsets: offsets)
        configStorage.saveQuickPaths(quickPaths)
    }
    
    // MARK: - 应用设置操作
    
    public func setDefaultTerminal(id: String) {
        for i in 0..<terminalApps.count {
            terminalApps[i].isDefault = (terminalApps[i].id == id)
        }
        configStorage.saveTerminalApps(terminalApps)
    }
    
    public func setDefaultEditor(id: String) {
        for i in 0..<editorApps.count {
            editorApps[i].isDefault = (editorApps[i].id == id)
        }
        configStorage.saveEditorApps(editorApps)
    }
    
    // MARK: - 打开系统扩展设置面板

    public func refreshExtensionStatus() {
        isExtensionEnabled = FIFinderSyncController.isExtensionEnabled
    }
    
    public func openSystemExtensionPreferences() {
        // 由 FinderSync 框架定位到当前 macOS 版本对应的正确启用界面。
        FIFinderSyncController.showExtensionManagementInterface()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.refreshExtensionStatus()
        }
    }
    
    private func showStatus(_ msg: String) {
        statusMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            if self?.statusMessage == msg {
                self?.statusMessage = nil
            }
        }
    }
}
