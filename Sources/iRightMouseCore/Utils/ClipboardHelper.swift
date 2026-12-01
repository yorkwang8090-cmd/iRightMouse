import AppKit

public enum PathCopyStyle: Sendable {
    case posix           // 原始绝对路径: /Users/york/file.txt
    case shellEscaped    // Shell 转义/带双引号: "/Users/york/My Documents/file.txt"
    case fileURL         // file:///Users/york/file.txt
    case fileNameOnly    // file.txt
}

public enum ClipboardHelper {
    /// 格式化一组 URL 为指定风格文本
    public static func formatURLs(_ urls: [URL], style: PathCopyStyle) -> String {
        return urls.map { url in
            switch style {
            case .posix:
                return url.path
            case .shellEscaped:
                let path = url.path
                if path.contains(" ") || path.contains("(") || path.contains(")") || path.contains("&") {
                    return "\"\(path.replacingOccurrences(of: "\"", with: "\\\""))\""
                }
                return path
            case .fileURL:
                return url.absoluteString
            case .fileNameOnly:
                return url.lastPathComponent
            }
        }.joined(separator: "\n")
    }
    
    /// 将文本写入剪贴板
    @discardableResult
    public static func copyToPasteboard(text: String) -> Bool {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        return pasteboard.setString(text, forType: .string)
    }
}
