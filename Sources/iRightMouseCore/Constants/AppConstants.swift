import Foundation

public enum AppConstants {
    /// App Group 标识符
    public static let appGroupIdentifier = "group.com.york.iRightMouse"
    
    /// Darwin 跨进程通知名称 (配置更新广播)
    public static let configChangedNotificationName = "com.york.iRightMouse.configChanged"
    
    /// 获取当前用户真实的 Home 目录
    public static var realUserHomeDirectory: URL {
        let userName = NSUserName()
        let path = "/Users/\(userName)"
        if FileManager.default.fileExists(atPath: path) {
            return URL(fileURLWithPath: path)
        }
        return URL(fileURLWithPath: NSHomeDirectory())
    }
    
    /// 主 App 本地 Application Support 目录 (~/Library/Application Support/iRightMouse)
    public static var mainAppSupportURL: URL {
        let dir = realUserHomeDirectory
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("iRightMouse", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    /// 扩展独立沙盒容器内的 Application Support 目录
    public static var extensionContainerSupportURL: URL {
        let dir = realUserHomeDirectory
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Containers", isDirectory: true)
            .appendingPathComponent("com.york.iRightMouse.FinderSync", isDirectory: true)
            .appendingPathComponent("Data", isDirectory: true)
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("iRightMouse", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    /// 当前进程可访问的存储目录
    public static var sharedContainerURL: URL {
        let currentHome = NSHomeDirectory()
        if currentHome.contains("Containers/com.york.iRightMouse.FinderSync") {
            // 在扩展沙盒内部直接使用本地沙盒目录
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let dir = appSupport.appendingPathComponent("iRightMouse", isDirectory: true)
            if !FileManager.default.fileExists(atPath: dir.path) {
                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            }
            return dir
        }
        return mainAppSupportURL
    }
    
    /// 模板文件存储目录
    public static var templatesDirectoryURL: URL {
        let dir = sharedContainerURL.appendingPathComponent("Templates", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    /// 配置文件路径
    public static var configFileURL: URL {
        return sharedContainerURL.appendingPathComponent("config.json")
    }
}
