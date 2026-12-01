import AppKit

public enum ShellHelper {
    /// 获取当前 Finder 隐藏文件显示状态
    public static func isShowingHiddenFiles() -> Bool {
        let task = Process()
        task.launchPath = "/usr/bin/defaults"
        task.arguments = ["read", "com.apple.finder", "AppleShowAllFiles"]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        
        do {
            try task.run()
            task.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) {
                return output == "1" || output.lowercased() == "true" || output.lowercased() == "yes"
            }
        } catch {
            return false
        }
        return false
    }
    
    /// 切换隐藏文件显示状态
    @discardableResult
    public static func toggleHiddenFiles() -> Bool {
        let current = isShowingHiddenFiles()
        let targetValue = !current ? "true" : "false"
        
        let script = """
        defaults write com.apple.finder AppleShowAllFiles -bool \(targetValue)
        defaults write com.apple.Finder AppleShowAllFiles -bool \(targetValue)
        killall Finder
        """
        
        let task = Process()
        task.launchPath = "/bin/sh"
        task.arguments = ["-c", script]
        
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus == 0
        } catch {
            return false
        }
    }
}
