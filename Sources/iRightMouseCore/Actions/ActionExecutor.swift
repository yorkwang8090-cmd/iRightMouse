import AppKit
import Foundation

/// 动作执行核心类
public final class ActionExecutor: @unchecked Sendable {
    public static let shared = ActionExecutor()
    
    private let fileManager = FileManager.default
    
    public init() {}
    
    // MARK: - 辅助解析目标目录
    
    /// 确保解析出有效的目录 URL
    public func resolveDirectoryURL(from url: URL) -> URL {
        var isDir: ObjCBool = false
        if fileManager.fileExists(atPath: url.path, isDirectory: &isDir) {
            if isDir.boolValue {
                return url
            } else {
                return url.deletingLastPathComponent()
            }
        }
        return url
    }
    
    // MARK: - 1. 新建文件 (带自动重名递增算法)
    
    /// 计算不冲突的文件 URL
    public func generateUniqueFileURL(in directoryURL: URL, baseName: String, fileExtension: String) -> URL {
        let cleanExt = fileExtension.trimmingCharacters(in: CharacterSet(charactersIn: "."))
        let extSuffix = cleanExt.isEmpty ? "" : ".\(cleanExt)"
        
        let initialURL = directoryURL.appendingPathComponent("\(baseName)\(extSuffix)")
        if !fileManager.fileExists(atPath: initialURL.path) {
            return initialURL
        }
        
        var index = 2
        while true {
            let candidateName = "\(baseName) \(index)\(extSuffix)"
            let candidateURL = directoryURL.appendingPathComponent(candidateName)
            if !fileManager.fileExists(atPath: candidateURL.path) {
                return candidateURL
            }
            index += 1
        }
    }
    
    /// 在指定目录下基于模板创建新文件
    @discardableResult
    public func createNewFile(at rawURL: URL, template: TemplateModel) throws -> URL {
        let directoryURL = resolveDirectoryURL(from: rawURL)
        
        // 确保目标目录存在
        if !fileManager.fileExists(atPath: directoryURL.path) {
            try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        }
        
        let targetURL = generateUniqueFileURL(
            in: directoryURL,
            baseName: template.defaultFileName,
            fileExtension: template.fileExtension
        )
        
        let data = TemplateStorage.shared.templateData(for: template) ?? Data()
        var created = fileManager.createFile(atPath: targetURL.path, contents: data)
        
        if !created {
            do {
                try data.write(to: targetURL, options: [.atomic])
                created = true
            } catch {
                NSLog(">>> [iRightMouse] Failed to write file at %@: %@", targetURL.path, error.localizedDescription)
                throw NSError(
                    domain: "iRightMouseError",
                    code: 1001,
                    userInfo: [NSLocalizedDescriptionKey: "无法在目录 \(directoryURL.path) 中创建文件: \(error.localizedDescription)"]
                )
            }
        }
        
        // 在 Finder 中高亮选中该新文件
        DispatchQueue.main.async {
            NSWorkspace.shared.selectFile(targetURL.path, inFileViewerRootedAtPath: directoryURL.path)
        }
        
        return targetURL
    }
    
    // MARK: - 2. 打开终端
    
    /// 在指定终端中打开目录
    public func openInTerminal(directoryURL: URL, terminalItem: AppInfoItem? = nil) {
        let item = terminalItem ?? ConfigStorage.shared.loadTerminalApps().first { $0.isEnabled && $0.isDefault } ?? AppInfoItem.defaultTerminals[0]
        let targetDir = resolveDirectoryURL(from: directoryURL)
        let dirPath = targetDir.path
        let safePath = dirPath.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        
        if item.bundleIdentifier == "com.apple.Terminal" {
            if let appURL = AppDiscovery.applicationURL(for: item) {
                let config = NSWorkspace.OpenConfiguration()
                config.activates = true
                NSWorkspace.shared.open([targetDir], withApplicationAt: appURL, configuration: config) { _, error in
                    if error != nil {
                        DispatchQueue.main.async {
                            let script = """
                            tell application "Terminal"
                                do script "cd " & quoted form of "\(safePath)"
                                activate
                            end tell
                            """
                            var err: NSDictionary?
                            if let appleScript = NSAppleScript(source: script) {
                                appleScript.executeAndReturnError(&err)
                            }
                        }
                    }
                }
            } else {
                let script = """
                tell application "Terminal"
                    do script "cd " & quoted form of "\(safePath)"
                    activate
                end tell
                """
                var err: NSDictionary?
                if let appleScript = NSAppleScript(source: script) {
                    appleScript.executeAndReturnError(&err)
                }
            }
            return
        }
        
        if item.bundleIdentifier == "com.googlecode.iterm2" {
            let script = """
            tell application "iTerm"
                activate
                try
                    set currentWindow to current window
                    set newTab to (create tab with default profile in currentWindow)
                    tell current session of currentWindow
                        write text "cd " & quoted form of "\(safePath)"
                    end tell
                on error
                    create window with default profile
                    tell current session of current window
                        write text "cd " & quoted form of "\(safePath)"
                    end tell
                end try
            end tell
            """
            var error: NSDictionary?
            if let appleScript = NSAppleScript(source: script) {
                let _ = appleScript.executeAndReturnError(&error)
                if error == nil {
                    return
                }
            }
            
            if let appURL = AppDiscovery.applicationURL(for: item) {
                let config = NSWorkspace.OpenConfiguration()
                config.activates = true
                NSWorkspace.shared.open([targetDir], withApplicationAt: appURL, configuration: config, completionHandler: nil)
            }
            return
        }
        
        // 其它终端 (如 Warp / Alacritty / Ghostty / Kitty)
        if let appURL = AppDiscovery.applicationURL(for: item) {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.open([targetDir], withApplicationAt: appURL, configuration: config, completionHandler: nil)
        }
    }
    
    // MARK: - 3. 在代码编辑器中打开
    
    /// 在代码编辑器中打开文件或目录
    public func openInEditor(urls: [URL], editorItem: AppInfoItem? = nil) {
        let item = editorItem ?? ConfigStorage.shared.loadEditorApps().first { $0.isEnabled && $0.isDefault } ?? AppInfoItem.defaultEditors[0]
        
        if let appURL = AppDiscovery.applicationURL(for: item) {
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.open(urls, withApplicationAt: appURL, configuration: config, completionHandler: nil)
        }
    }
    
    // MARK: - 4. 复制路径与信息
    
    /// 复制格式化路径到剪贴板
    @discardableResult
    public func copyPaths(urls: [URL], style: PathCopyStyle) -> Bool {
        let text = ClipboardHelper.formatURLs(urls, style: style)
        return ClipboardHelper.copyToPasteboard(text: text)
    }
    
    // MARK: - 5. 常用目录跳转与文件移动
    
    /// 在 Finder 中打开常用目录
    public func jumpToDirectory(url: URL) {
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        NSWorkspace.shared.open(url)
    }
    
    /// 移动或复制文件到目标目录
    public func transferItems(urls: [URL], destinationDirectory: URL, isMove: Bool) throws {
        if !fileManager.fileExists(atPath: destinationDirectory.path) {
            try fileManager.createDirectory(at: destinationDirectory, withIntermediateDirectories: true)
        }
        
        for sourceURL in urls {
            let baseName = sourceURL.deletingPathExtension().lastPathComponent
            let ext = sourceURL.pathExtension
            let destURL = generateUniqueFileURL(in: destinationDirectory, baseName: baseName, fileExtension: ext)
            
            if isMove {
                try fileManager.moveItem(at: sourceURL, to: destURL)
            } else {
                try fileManager.copyItem(at: sourceURL, to: destURL)
            }
        }
    }
    
    // MARK: - 6. 彻底删除
    
    /// 彻底删除文件（跳过废纸篓）
    public func deleteImmediately(urls: [URL]) throws {
        for url in urls {
            try fileManager.removeItem(at: url)
        }
    }
    
    // MARK: - 7. 切换隐藏文件
    
    /// 切换隐藏文件显示状态
    @discardableResult
    public func toggleHiddenFiles() -> Bool {
        return ShellHelper.toggleHiddenFiles()
    }
}
