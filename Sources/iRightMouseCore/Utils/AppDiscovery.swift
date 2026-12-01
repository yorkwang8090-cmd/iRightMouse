import AppKit

public enum AppDiscovery {
    /// 检查指定应用是否已安装在本机
    public static func isAppInstalled(bundleIdentifier: String, defaultPath: String? = nil) -> Bool {
        if NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) != nil {
            return true
        }
        if let path = defaultPath {
            if FileManager.default.fileExists(atPath: path) {
                return true
            }
            // 检查用户主目录下的 Applications
            let home = NSHomeDirectory()
            let userAppPath = (home as NSString).appendingPathComponent(path.replacingOccurrences(of: "/Applications", with: "Applications"))
            if FileManager.default.fileExists(atPath: userAppPath) {
                return true
            }
        }
        return false
    }
    
    /// 获取应用可执行的 URL
    public static func applicationURL(for item: AppInfoItem) -> URL? {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: item.bundleIdentifier) {
            return url
        }
        if FileManager.default.fileExists(atPath: item.defaultAppPath) {
            return URL(fileURLWithPath: item.defaultAppPath)
        }
        let home = NSHomeDirectory()
        let userAppPath = (home as NSString).appendingPathComponent(item.defaultAppPath.replacingOccurrences(of: "/Applications", with: "Applications"))
        if FileManager.default.fileExists(atPath: userAppPath) {
            return URL(fileURLWithPath: userAppPath)
        }
        return nil
    }
    
    /// 获取当前启用的终端列表 (且本机已安装)
    public static func availableTerminals() -> [AppInfoItem] {
        let all = ConfigStorage.shared.loadTerminalApps()
        let installed = all.filter { $0.isEnabled && isAppInstalled(bundleIdentifier: $0.bundleIdentifier, defaultPath: $0.defaultAppPath) }
        return installed.isEmpty ? [AppInfoItem.defaultTerminals[0]] : installed
    }
    
    /// 获取当前启用的代码编辑器列表 (且本机已安装)
    public static func availableEditors() -> [AppInfoItem] {
        let all = ConfigStorage.shared.loadEditorApps()
        let installed = all.filter { $0.isEnabled && isAppInstalled(bundleIdentifier: $0.bundleIdentifier, defaultPath: $0.defaultAppPath) }
        return installed.isEmpty ? [AppInfoItem.defaultEditors[0]] : installed
    }
}
