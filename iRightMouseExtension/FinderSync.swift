import AppKit
import FinderSync
import os.log
import iRightMouseCore

/// 访达（Finder）右键菜单同步扩展
@objc(FinderSync)
public final class FinderSync: FIFinderSync {
    
    private var configStorage = ConfigStorage.shared
    private var actionExecutor = ActionExecutor.shared
    
    public override init() {
        super.init()
        
        NSLog(">>> [iRightMouse] FinderSync.init() started")
        
        // 自动初始化与校验配置
        configStorage.checkAndInitializeDefaults()
        
        var monitoredURLs = Set<URL>()
        
        // 监控全局根路径与卷宗，使所有 Finder 窗口与桌面均能响应
        monitoredURLs.insert(URL(fileURLWithPath: "/", isDirectory: true))
        monitoredURLs.insert(URL(fileURLWithPath: "/Volumes", isDirectory: true))
        
        let home = AppConstants.realUserHomeDirectory
        monitoredURLs.insert(home)
        
        if let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first {
            monitoredURLs.insert(desktop)
        }
        if let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first {
            monitoredURLs.insert(downloads)
        }
        if let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            monitoredURLs.insert(documents)
        }
        
        FIFinderSyncController.default().directoryURLs = monitoredURLs
        
        // 设置角标
        if let badgeImage = makeTemplateImage(systemSymbolName: "cursorarrow.rays") {
            FIFinderSyncController.default().setBadgeImage(
                badgeImage,
                label: "iRightMouse",
                forBadgeIdentifier: "iRightMouseBadge"
            )
        }
        
        // 监听跨进程配置变更通知
        setupNotificationObserver()
        
        NSLog(">>> [iRightMouse] FinderSync.init() completed with %ld directoryURLs", monitoredURLs.count)
    }
    
    // MARK: - 跨进程通知监听
    
    private func setupNotificationObserver() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        let name = CFNotificationName(AppConstants.configChangedNotificationName as CFString)
        CFNotificationCenterAddObserver(
            center,
            observer,
            { _, observer, _, _, _ in
                guard let observer = observer else { return }
                let instance = Unmanaged<FinderSync>.fromOpaque(observer).takeUnretainedValue()
                instance.handleConfigChanged()
            },
            name.rawValue,
            nil,
            .deliverImmediately
        )
    }
    
    private func handleConfigChanged() {
        NSLog(">>> [iRightMouse] Received config changed notification, reloading payload...")
        _ = configStorage.loadPayload()
    }
    
    // MARK: - 图标深浅色自适应辅助方法
    
    private func makeTemplateImage(systemSymbolName: String) -> NSImage? {
        guard let symbol = NSImage(systemSymbolName: systemSymbolName, accessibilityDescription: nil) else {
            return nil
        }
        symbol.isTemplate = true
        return symbol
    }
    
    // MARK: - Finder 工具栏支持
    
    public override var toolbarItemName: String {
        return "iRightMouse"
    }
    
    public override var toolbarItemToolTip: String {
        return "iRightMouse 超级右键"
    }
    
    public override var toolbarItemImage: NSImage {
        return makeTemplateImage(systemSymbolName: "cursorarrow.rays") ?? NSImage()
    }
    
    public override func beginObservingDirectory(at url: URL) {
        NSLog(">>> [iRightMouse] beginObservingDirectory: %@", url.path)
    }
    
    public override func endObservingDirectory(at url: URL) {
        NSLog(">>> [iRightMouse] endObservingDirectory: %@", url.path)
    }
    
    // MARK: - 动态获取目标路径
    
    /// 获取当前操作的所在目录 URL（空白处、桌面或选中文件所在目录）
    private func currentTargetURL() -> URL {
        if let targeted = FIFinderSyncController.default().targetedURL() {
            return targeted
        }
        if let selected = FIFinderSyncController.default().selectedItemURLs()?.first {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: selected.path, isDirectory: &isDir) && isDir.boolValue {
                return selected
            } else {
                return selected.deletingLastPathComponent()
            }
        }
        if let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first {
            return desktop
        }
        return AppConstants.realUserHomeDirectory
    }
    
    /// 获取当前选中的文件/目录列表（若无选中则返回当前所在目录）
    private func currentSelectedOrTargetURLs() -> [URL] {
        if let selected = FIFinderSyncController.default().selectedItemURLs(), !selected.isEmpty {
            return selected
        }
        return [currentTargetURL()]
    }
    
    // MARK: - 动态构建右键菜单
    
    @objc public override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        let contextualMenu = NSMenu(title: "iRightMouse")
        let menuConfigs = configStorage.loadMenuItems().filter { $0.isEnabled }
        
        if menuKind == .contextualMenuForContainer || menuKind == .toolbarItemMenu {
            // 1. 空白处/桌面/工具栏菜单
            let containerURL = currentTargetURL()
            buildContainerMenu(menu: contextualMenu, containerURL: containerURL, configs: menuConfigs)
            return contextualMenu.items.isEmpty ? nil : contextualMenu
            
        } else if menuKind == .contextualMenuForItems {
            // 2. 选中具体文件/目录
            let selectedURLs = FIFinderSyncController.default().selectedItemURLs() ?? []
            if selectedURLs.isEmpty {
                return nil
            }
            
            buildItemsMenu(menu: contextualMenu, selectedURLs: selectedURLs, configs: menuConfigs)
            return contextualMenu.items.isEmpty ? nil : contextualMenu
        }
        
        return nil
    }
    
    // MARK: - 构建空白处上下文菜单
    
    private func buildContainerMenu(menu: NSMenu, containerURL: URL, configs: [MenuItemConfig]) {
        for config in configs where config.showOnContainer {
            switch config.type {
            case .separator:
                if !menu.items.isEmpty && !(menu.items.last?.isSeparatorItem ?? false) {
                    menu.addItem(NSMenuItem.separator())
                }
                
            case .newFileSubmenu:
                let newFileItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                newFileItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let subMenu = NSMenu(title: "新建文件")
                var templates = configStorage.loadTemplates().filter { $0.isEnabled }
                if templates.isEmpty {
                    templates = TemplateModel.builtInTemplates
                }
                
                for (index, template) in templates.enumerated() {
                    let item = NSMenuItem(
                        title: template.name,
                        action: #selector(handleNewFileAction(_:)),
                        keyEquivalent: ""
                    )
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: template.systemImage)
                    subMenu.addItem(item)
                }
                
                newFileItem.submenu = subMenu
                menu.addItem(newFileItem)
                
            case .openInTerminal:
                let terminalItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                terminalItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let terminals = AppDiscovery.availableTerminals()
                if terminals.count == 1 {
                    terminalItem.action = #selector(handleOpenTerminalAction(_:))
                    terminalItem.target = self
                    terminalItem.tag = 0
                    menu.addItem(terminalItem)
                } else {
                    let subMenu = NSMenu(title: "选择终端")
                    for (index, term) in terminals.enumerated() {
                        let item = NSMenuItem(
                            title: term.name,
                            action: #selector(handleOpenTerminalAction(_:)),
                            keyEquivalent: ""
                        )
                        item.target = self
                        item.tag = index
                        subMenu.addItem(item)
                    }
                    terminalItem.submenu = subMenu
                    menu.addItem(terminalItem)
                }
                
            case .openInEditor:
                let editorItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                editorItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let editors = AppDiscovery.availableEditors()
                if editors.count == 1 {
                    editorItem.action = #selector(handleOpenEditorAction(_:))
                    editorItem.target = self
                    editorItem.tag = 0
                    menu.addItem(editorItem)
                } else {
                    let subMenu = NSMenu(title: "选择编辑器")
                    for (index, ed) in editors.enumerated() {
                        let item = NSMenuItem(
                            title: ed.name,
                            action: #selector(handleOpenEditorAction(_:)),
                            keyEquivalent: ""
                        )
                        item.target = self
                        item.tag = index
                        subMenu.addItem(item)
                    }
                    editorItem.submenu = subMenu
                    menu.addItem(editorItem)
                }
                
            case .copyPath:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathPOSIX(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyPathQuoted:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathQuoted(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyPathURL:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathURL(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyFileName:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyFileName(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .quickJumpSubmenu:
                let quickJumpItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                quickJumpItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
                if quickPaths.isEmpty {
                    quickPaths = QuickPathItem.defaultQuickPaths
                }
                
                let subMenu = NSMenu(title: "常用目录")
                for (index, qp) in quickPaths.enumerated() {
                    let item = NSMenuItem(
                        title: qp.name,
                        action: #selector(handleQuickJumpAction(_:)),
                        keyEquivalent: ""
                    )
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: qp.systemImage)
                    subMenu.addItem(item)
                }
                quickJumpItem.submenu = subMenu
                menu.addItem(quickJumpItem)
                
            case .toggleHiddenFiles:
                let isShowing = ShellHelper.isShowingHiddenFiles()
                let title = isShowing ? "隐藏隐藏文件" : "显示隐藏文件"
                let item = NSMenuItem(title: title, action: #selector(handleToggleHiddenFiles(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .sendToSubmenu, .copyToSubmenu, .deleteImmediately:
                break
            }
        }
        
        cleanTrailingSeparators(menu: menu)
    }
    
    // MARK: - 构建选中文件上下文菜单
    
    private func buildItemsMenu(menu: NSMenu, selectedURLs: [URL], configs: [MenuItemConfig]) {
        for config in configs where config.showOnItems {
            switch config.type {
            case .separator:
                if !menu.items.isEmpty && !(menu.items.last?.isSeparatorItem ?? false) {
                    menu.addItem(NSMenuItem.separator())
                }
                
            case .newFileSubmenu:
                let newFileItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                newFileItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let subMenu = NSMenu(title: "新建文件")
                var templates = configStorage.loadTemplates().filter { $0.isEnabled }
                if templates.isEmpty {
                    templates = TemplateModel.builtInTemplates
                }
                
                for (index, template) in templates.enumerated() {
                    let item = NSMenuItem(
                        title: template.name,
                        action: #selector(handleNewFileAction(_:)),
                        keyEquivalent: ""
                    )
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: template.systemImage)
                    subMenu.addItem(item)
                }
                newFileItem.submenu = subMenu
                menu.addItem(newFileItem)
                
            case .openInTerminal:
                let item = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let terminals = AppDiscovery.availableTerminals()
                if terminals.count == 1 {
                    item.action = #selector(handleOpenTerminalAction(_:))
                    item.target = self
                    item.tag = 0
                    menu.addItem(item)
                } else {
                    let subMenu = NSMenu(title: "选择终端")
                    for (index, term) in terminals.enumerated() {
                        let subItem = NSMenuItem(
                            title: term.name,
                            action: #selector(handleOpenTerminalAction(_:)),
                            keyEquivalent: ""
                        )
                        subItem.target = self
                        subItem.tag = index
                        subMenu.addItem(subItem)
                    }
                    item.submenu = subMenu
                    menu.addItem(item)
                }
                
            case .openInEditor:
                let item = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                
                let editors = AppDiscovery.availableEditors()
                if editors.count == 1 {
                    item.action = #selector(handleOpenEditorAction(_:))
                    item.target = self
                    item.tag = 0
                    menu.addItem(item)
                } else {
                    let subMenu = NSMenu(title: "选择编辑器")
                    for (index, ed) in editors.enumerated() {
                        let subItem = NSMenuItem(
                            title: ed.name,
                            action: #selector(handleOpenEditorAction(_:)),
                            keyEquivalent: ""
                        )
                        subItem.target = self
                        subItem.tag = index
                        subMenu.addItem(subItem)
                    }
                    item.submenu = subMenu
                    menu.addItem(item)
                }
                
            case .copyPath:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathPOSIX(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyPathQuoted:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathQuoted(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyPathURL:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyPathURL(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .copyFileName:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleCopyFileName(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .sendToSubmenu:
                let sendToItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                sendToItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
                if quickPaths.isEmpty {
                    quickPaths = QuickPathItem.defaultQuickPaths
                }
                let subMenu = NSMenu(title: "移动到")
                for (index, qp) in quickPaths.enumerated() {
                    let item = NSMenuItem(title: qp.name, action: #selector(handleTransferMoveAction(_:)), keyEquivalent: "")
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: qp.systemImage)
                    subMenu.addItem(item)
                }
                sendToItem.submenu = subMenu
                menu.addItem(sendToItem)
                
            case .copyToSubmenu:
                let copyToItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                copyToItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
                if quickPaths.isEmpty {
                    quickPaths = QuickPathItem.defaultQuickPaths
                }
                let subMenu = NSMenu(title: "复制到")
                for (index, qp) in quickPaths.enumerated() {
                    let item = NSMenuItem(title: qp.name, action: #selector(handleTransferCopyAction(_:)), keyEquivalent: "")
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: qp.systemImage)
                    subMenu.addItem(item)
                }
                copyToItem.submenu = subMenu
                menu.addItem(copyToItem)
                
            case .quickJumpSubmenu:
                let quickJumpItem = NSMenuItem(title: config.displayTitle, action: nil, keyEquivalent: "")
                quickJumpItem.image = makeTemplateImage(systemSymbolName: config.systemImage)
                var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
                if quickPaths.isEmpty {
                    quickPaths = QuickPathItem.defaultQuickPaths
                }
                let subMenu = NSMenu(title: "常用目录")
                for (index, qp) in quickPaths.enumerated() {
                    let item = NSMenuItem(title: qp.name, action: #selector(handleQuickJumpAction(_:)), keyEquivalent: "")
                    item.target = self
                    item.tag = index
                    item.image = makeTemplateImage(systemSymbolName: qp.systemImage)
                    subMenu.addItem(item)
                }
                quickJumpItem.submenu = subMenu
                menu.addItem(quickJumpItem)
                
            case .deleteImmediately:
                let item = NSMenuItem(title: config.displayTitle, action: #selector(handleDeleteImmediately(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
                
            case .toggleHiddenFiles:
                let isShowing = ShellHelper.isShowingHiddenFiles()
                let title = isShowing ? "隐藏隐藏文件" : "显示隐藏文件"
                let item = NSMenuItem(title: title, action: #selector(handleToggleHiddenFiles(_:)), keyEquivalent: "")
                item.target = self
                item.image = makeTemplateImage(systemSymbolName: config.systemImage)
                menu.addItem(item)
            }
        }
        
        cleanTrailingSeparators(menu: menu)
    }
    
    private func cleanTrailingSeparators(menu: NSMenu) {
        while let last = menu.items.last, last.isSeparatorItem {
            menu.removeItem(last)
        }
    }
    
    // MARK: - 事件响应处理 Action Selectors
    
    @objc private func handleNewFileAction(_ sender: NSMenuItem) {
        let targetURL = currentTargetURL()
        var allTemplates = configStorage.loadTemplates().filter { $0.isEnabled }
        if allTemplates.isEmpty {
            allTemplates = TemplateModel.builtInTemplates
        }
        
        let template: TemplateModel
        if sender.tag >= 0 && sender.tag < allTemplates.count {
            template = allTemplates[sender.tag]
        } else if let found = allTemplates.first(where: { $0.name == sender.title }) {
            template = found
        } else {
            template = allTemplates.first ?? TemplateModel.builtInTemplates[0]
        }
        
        NSLog(">>> [iRightMouse] handleNewFileAction: template='%@', targetURL='%@'", template.name, targetURL.path)
        do {
            let fileURL = try actionExecutor.createNewFile(at: targetURL, template: template)
            NSLog(">>> [iRightMouse] Successfully created new file at %@", fileURL.path)
        } catch {
            NSLog(">>> [iRightMouse] Failed to create new file: %@", error.localizedDescription)
        }
    }
    
    @objc private func handleOpenTerminalAction(_ sender: NSMenuItem) {
        let targetURL = currentTargetURL()
        let terminals = AppDiscovery.availableTerminals()
        
        let terminal: AppInfoItem
        if sender.tag >= 0 && sender.tag < terminals.count {
            terminal = terminals[sender.tag]
        } else if let found = terminals.first(where: { $0.name == sender.title }) {
            terminal = found
        } else {
            terminal = terminals.first ?? AppInfoItem.defaultTerminals[0]
        }
        
        NSLog(">>> [iRightMouse] Opening terminal '%@' at '%@'", terminal.name, targetURL.path)
        actionExecutor.openInTerminal(directoryURL: targetURL, terminalItem: terminal)
    }
    
    @objc private func handleOpenEditorAction(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        let editors = AppDiscovery.availableEditors()
        
        let editor: AppInfoItem
        if sender.tag >= 0 && sender.tag < editors.count {
            editor = editors[sender.tag]
        } else if let found = editors.first(where: { $0.name == sender.title }) {
            editor = found
        } else {
            editor = editors.first ?? AppInfoItem.defaultEditors[0]
        }
        
        NSLog(">>> [iRightMouse] Opening editor '%@' with %ld URLs", editor.name, urls.count)
        actionExecutor.openInEditor(urls: urls, editorItem: editor)
    }
    
    @objc private func handleQuickJumpAction(_ sender: NSMenuItem) {
        var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
        if quickPaths.isEmpty {
            quickPaths = QuickPathItem.defaultQuickPaths
        }
        
        let quickPath: QuickPathItem?
        if sender.tag >= 0 && sender.tag < quickPaths.count {
            quickPath = quickPaths[sender.tag]
        } else {
            quickPath = quickPaths.first(where: { $0.name == sender.title })
        }
        
        if let qp = quickPath {
            NSLog(">>> [iRightMouse] Quick jump to '%@'", qp.url.path)
            actionExecutor.jumpToDirectory(url: qp.url)
        }
    }
    
    @objc private func handleCopyPathPOSIX(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        NSLog(">>> [iRightMouse] Copy POSIX path for %ld URLs", urls.count)
        actionExecutor.copyPaths(urls: urls, style: .posix)
    }
    
    @objc private func handleCopyPathQuoted(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        NSLog(">>> [iRightMouse] Copy shell quoted path for %ld URLs", urls.count)
        actionExecutor.copyPaths(urls: urls, style: .shellEscaped)
    }
    
    @objc private func handleCopyPathURL(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        NSLog(">>> [iRightMouse] Copy file URL for %ld URLs", urls.count)
        actionExecutor.copyPaths(urls: urls, style: .fileURL)
    }
    
    @objc private func handleCopyFileName(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        NSLog(">>> [iRightMouse] Copy filename for %ld URLs", urls.count)
        actionExecutor.copyPaths(urls: urls, style: .fileNameOnly)
    }
    
    @objc private func handleTransferMoveAction(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
        if quickPaths.isEmpty {
            quickPaths = QuickPathItem.defaultQuickPaths
        }
        
        let destDir: URL
        if sender.tag >= 0 && sender.tag < quickPaths.count {
            destDir = quickPaths[sender.tag].url
        } else if let found = quickPaths.first(where: { $0.name == sender.title }) {
            destDir = found.url
        } else {
            return
        }
        
        NSLog(">>> [iRightMouse] Transfer (Move) %ld URLs to '%@'", urls.count, destDir.path)
        try? actionExecutor.transferItems(urls: urls, destinationDirectory: destDir, isMove: true)
    }
    
    @objc private func handleTransferCopyAction(_ sender: NSMenuItem) {
        let urls = currentSelectedOrTargetURLs()
        var quickPaths = configStorage.loadQuickPaths().filter { $0.isEnabled }
        if quickPaths.isEmpty {
            quickPaths = QuickPathItem.defaultQuickPaths
        }
        
        let destDir: URL
        if sender.tag >= 0 && sender.tag < quickPaths.count {
            destDir = quickPaths[sender.tag].url
        } else if let found = quickPaths.first(where: { $0.name == sender.title }) {
            destDir = found.url
        } else {
            return
        }
        
        NSLog(">>> [iRightMouse] Transfer (Copy) %ld URLs to '%@'", urls.count, destDir.path)
        try? actionExecutor.transferItems(urls: urls, destinationDirectory: destDir, isMove: false)
    }
    
    @objc private func handleDeleteImmediately(_ sender: NSMenuItem) {
        let urls = FIFinderSyncController.default().selectedItemURLs() ?? []
        if !urls.isEmpty {
            NSLog(">>> [iRightMouse] Delete immediately %ld URLs", urls.count)
            try? actionExecutor.deleteImmediately(urls: urls)
        }
    }
    
    @objc private func handleToggleHiddenFiles(_ sender: NSMenuItem) {
        NSLog(">>> [iRightMouse] Toggle hidden files")
        actionExecutor.toggleHiddenFiles()
    }
}
