import Foundation

/// 模板分类
public enum TemplateCategory: String, Codable, CaseIterable, Sendable {
    case document = "文档与办公"
    case code = "代码与脚本"
    case data = "数据与配置"
    case custom = "自定义模板"
}

/// 模板文件数据模型
public struct TemplateModel: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String             // 展示名称，如 "Markdown 笔记"
    public var defaultFileName: String  // 默认生成文件名，如 "新建笔记"
    public var fileExtension: String    // 扩展名，如 "md"
    public var category: TemplateCategory
    public var isBuiltIn: Bool          // 是否为内置模板
    public var isEnabled: Bool          // 是否启用
    public var orderIndex: Int
    public var systemImage: String      // 图标
    public var templateFileName: String? // 对应 Templates 目录下的真实模板文件名
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        defaultFileName: String,
        fileExtension: String,
        category: TemplateCategory = .document,
        isBuiltIn: Bool = false,
        isEnabled: Bool = true,
        orderIndex: Int = 0,
        systemImage: String = "doc",
        templateFileName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.defaultFileName = defaultFileName
        self.fileExtension = fileExtension.trimmingCharacters(in: CharacterSet(charactersIn: "."))
        self.category = category
        self.isBuiltIn = isBuiltIn
        self.isEnabled = isEnabled
        self.orderIndex = orderIndex
        self.systemImage = systemImage
        self.templateFileName = templateFileName
    }
    
    /// 格式化完整默认文件名
    public var fullDefaultFileName: String {
        if fileExtension.isEmpty {
            return defaultFileName
        }
        return "\(defaultFileName).\(fileExtension)"
    }
    
    /// 系统内置默认模板列表
    public static var builtInTemplates: [TemplateModel] {
        return [
            TemplateModel(
                name: "纯文本文件 (.txt)",
                defaultFileName: "新建文本文件",
                fileExtension: "txt",
                category: .document,
                isBuiltIn: true,
                orderIndex: 0,
                systemImage: "doc.text",
                templateFileName: "template.txt"
            ),
            TemplateModel(
                name: "Markdown 笔记 (.md)",
                defaultFileName: "新建笔记",
                fileExtension: "md",
                category: .document,
                isBuiltIn: true,
                orderIndex: 1,
                systemImage: "list.bullet.rectangle",
                templateFileName: "template.md"
            ),
            TemplateModel(
                name: "Word 文档 (.docx)",
                defaultFileName: "新建 Word 文档",
                fileExtension: "docx",
                category: .document,
                isBuiltIn: true,
                orderIndex: 2,
                systemImage: "doc.richtext",
                templateFileName: "template.docx"
            ),
            TemplateModel(
                name: "Excel 表格 (.xlsx)",
                defaultFileName: "新建 Excel 表格",
                fileExtension: "xlsx",
                category: .document,
                isBuiltIn: true,
                orderIndex: 3,
                systemImage: "tablecells",
                templateFileName: "template.xlsx"
            ),
            TemplateModel(
                name: "PowerPoint 演示文稿 (.pptx)",
                defaultFileName: "新建幻灯片",
                fileExtension: "pptx",
                category: .document,
                isBuiltIn: true,
                orderIndex: 4,
                systemImage: "rectangle.inset.filled.and.person.filled",
                templateFileName: "template.pptx"
            ),
            TemplateModel(
                name: "JSON 配置文件 (.json)",
                defaultFileName: "config",
                fileExtension: "json",
                category: .data,
                isBuiltIn: true,
                orderIndex: 5,
                systemImage: "curlybraces",
                templateFileName: "template.json"
            ),
            TemplateModel(
                name: "Shell 脚本 (.sh)",
                defaultFileName: "script",
                fileExtension: "sh",
                category: .code,
                isBuiltIn: true,
                orderIndex: 6,
                systemImage: "applescript",
                templateFileName: "template.sh"
            )
        ]
    }
}
