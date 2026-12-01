import Foundation

/// 完整配置聚合模型
public struct AppSettingsPayload: Codable, Sendable {
    public var menuItems: [MenuItemConfig]
    public var templates: [TemplateModel]
    public var quickPaths: [QuickPathItem]
    public var terminalApps: [AppInfoItem]
    public var editorApps: [AppInfoItem]
    
    public static var `default`: AppSettingsPayload {
        return AppSettingsPayload(
            menuItems: MenuItemConfig.defaultList,
            templates: TemplateModel.builtInTemplates,
            quickPaths: QuickPathItem.defaultQuickPaths,
            terminalApps: AppInfoItem.defaultTerminals,
            editorApps: AppInfoItem.defaultEditors
        )
    }
}

/// 配置存储管理器 (支持跨主程序与扩展沙盒双向同步)
public final class ConfigStorage: @unchecked Sendable {
    public static let shared = ConfigStorage()
    
    private let lock = NSLock()
    private var cachedPayload: AppSettingsPayload?
    private let customConfigDirectoryURL: URL?
    
    public init(configDirectoryURL: URL? = nil) {
        self.customConfigDirectoryURL = configDirectoryURL
        checkAndInitializeDefaults()
    }
    
    private var configFileURL: URL {
        if let dir = customConfigDirectoryURL {
            return dir.appendingPathComponent("config.json")
        }
        return AppConstants.configFileURL
    }
    
    private var mainAppSupportURL: URL {
        if let dir = customConfigDirectoryURL {
            return dir
        }
        return AppConstants.mainAppSupportURL
    }
    
    private var extensionContainerSupportURL: URL {
        if let dir = customConfigDirectoryURL {
            return dir
        }
        return AppConstants.extensionContainerSupportURL
    }
    
    // MARK: - 首次启动初始化与自动迁移
    
    public func checkAndInitializeDefaults() {
        lock.lock()
        defer { lock.unlock() }
        
        let fileURL = configFileURL
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            savePayloadUnsafe(AppSettingsPayload.default)
            return
        }
        
        // 自动迁移旧配置：确保 newFileSubmenu 具备 isEnabled = true 与 showOnItems = true
        if let data = try? Data(contentsOf: fileURL),
           var payload = try? JSONDecoder().decode(AppSettingsPayload.self, from: data) {
            var modified = false
            for i in 0..<payload.menuItems.count {
                if payload.menuItems[i].type == .newFileSubmenu {
                    if !payload.menuItems[i].isEnabled {
                        payload.menuItems[i].isEnabled = true
                        modified = true
                    }
                    if !payload.menuItems[i].showOnItems {
                        payload.menuItems[i].showOnItems = true
                        modified = true
                    }
                    if payload.menuItems[i].customTitle == "自定义新建" {
                        payload.menuItems[i].customTitle = nil
                        modified = true
                    }
                }
            }
            
            // 清理测试残留数据
            let beforeCount = payload.templates.count
            payload.templates.removeAll { $0.name == "测试模板" }
            if payload.templates.count != beforeCount {
                modified = true
            }
            
            if modified {
                savePayloadUnsafe(payload)
            }
        }
    }
    
    // MARK: - 完整配置读写
    
    public func loadPayload() -> AppSettingsPayload {
        lock.lock()
        defer { lock.unlock() }
        
        // 1. 优先读取当前进程上下文的 config.json
        let fileURL = configFileURL
        if let data = try? Data(contentsOf: fileURL),
           let payload = try? JSONDecoder().decode(AppSettingsPayload.self, from: data) {
            self.cachedPayload = payload
            return payload
        }
        
        // 2. 尝试读取主目录下的 config.json
        let mainFileURL = mainAppSupportURL.appendingPathComponent("config.json")
        if let data = try? Data(contentsOf: mainFileURL),
           let payload = try? JSONDecoder().decode(AppSettingsPayload.self, from: data) {
            self.cachedPayload = payload
            return payload
        }
        
        let fallback = AppSettingsPayload.default
        self.cachedPayload = fallback
        return fallback
    }
    
    private func savePayloadUnsafe(_ payload: AppSettingsPayload) {
        self.cachedPayload = payload
        guard let data = try? JSONEncoder().encode(payload) else { return }
        
        // 1. 写入主 App 存储目录
        let mainFileURL = mainAppSupportURL.appendingPathComponent("config.json")
        try? data.write(to: mainFileURL, options: [.atomic])
        
        // 2. 自动同步写入 Extension 沙盒容器目录 (使扩展无需跨沙盒直接读取)
        let extFileURL = extensionContainerSupportURL.appendingPathComponent("config.json")
        if extFileURL.path != mainFileURL.path {
            try? data.write(to: extFileURL, options: [.atomic])
        }
        
        // 3. 同时同步模板目录
        syncTemplatesDirectory()
    }
    
    private func syncTemplatesDirectory() {
        let srcDir = mainAppSupportURL.appendingPathComponent("Templates", isDirectory: true)
        let dstDir = extensionContainerSupportURL.appendingPathComponent("Templates", isDirectory: true)
        
        if srcDir.path == dstDir.path { return }
        
        if FileManager.default.fileExists(atPath: srcDir.path) {
            if !FileManager.default.fileExists(atPath: dstDir.path) {
                try? FileManager.default.createDirectory(at: dstDir, withIntermediateDirectories: true)
            }
            if let files = try? FileManager.default.contentsOfDirectory(atPath: srcDir.path) {
                for file in files {
                    let srcFile = srcDir.appendingPathComponent(file)
                    let dstFile = dstDir.appendingPathComponent(file)
                    if !FileManager.default.fileExists(atPath: dstFile.path) {
                        try? FileManager.default.copyItem(at: srcFile, to: dstFile)
                    }
                }
            }
        }
    }
    
    // MARK: - 菜单项配置读写
    
    public func loadMenuItems() -> [MenuItemConfig] {
        return loadPayload().menuItems.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    public func saveMenuItems(_ items: [MenuItemConfig]) {
        lock.lock()
        var payload = cachedPayload ?? loadPayload()
        payload.menuItems = items
        savePayloadUnsafe(payload)
        lock.unlock()
        notifyConfigChanged()
    }
    
    // MARK: - 模板配置读写
    
    public func loadTemplates() -> [TemplateModel] {
        return loadPayload().templates.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    public func saveTemplates(_ templates: [TemplateModel]) {
        lock.lock()
        var payload = cachedPayload ?? loadPayload()
        payload.templates = templates
        savePayloadUnsafe(payload)
        lock.unlock()
        notifyConfigChanged()
    }
    
    // MARK: - 常用路径读写
    
    public func loadQuickPaths() -> [QuickPathItem] {
        return loadPayload().quickPaths.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    public func saveQuickPaths(_ paths: [QuickPathItem]) {
        lock.lock()
        var payload = cachedPayload ?? loadPayload()
        payload.quickPaths = paths
        savePayloadUnsafe(payload)
        lock.unlock()
        notifyConfigChanged()
    }
    
    // MARK: - 终端与编辑器配置读写
    
    public func loadTerminalApps() -> [AppInfoItem] {
        return loadPayload().terminalApps.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    public func saveTerminalApps(_ apps: [AppInfoItem]) {
        lock.lock()
        var payload = cachedPayload ?? loadPayload()
        payload.terminalApps = apps
        savePayloadUnsafe(payload)
        lock.unlock()
        notifyConfigChanged()
    }
    
    public func loadEditorApps() -> [AppInfoItem] {
        return loadPayload().editorApps.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    public func saveEditorApps(_ apps: [AppInfoItem]) {
        lock.lock()
        var payload = cachedPayload ?? loadPayload()
        payload.editorApps = apps
        savePayloadUnsafe(payload)
        lock.unlock()
        notifyConfigChanged()
    }
    
    // MARK: - 跨进程广播通知
    
    public func notifyConfigChanged() {
        let notificationName = CFNotificationName(AppConstants.configChangedNotificationName as CFString)
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            notificationName,
            nil,
            nil,
            true
        )
    }
}
