import Foundation

/// 模板文件存储管理器
public final class TemplateStorage: @unchecked Sendable {
    public static let shared = TemplateStorage()
    
    private let fileManager = FileManager.default
    private let templatesDir: URL
    
    public init(templatesDirectory: URL = AppConstants.templatesDirectoryURL) {
        self.templatesDir = templatesDirectory
        ensureTemplatesDirectoryExists()
        setupBuiltInTemplateFilesIfNeeded()
    }
    
    private func ensureTemplatesDirectoryExists() {
        if !fileManager.fileExists(atPath: templatesDir.path) {
            try? fileManager.createDirectory(at: templatesDir, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - 初始化内置模板文件
    
    public func setupBuiltInTemplateFilesIfNeeded() {
        // 1. txt
        createDefaultFileIfNotExists(name: "template.txt", content: "".data(using: .utf8)!)
        
        // 2. md
        let mdContent = "# 新建 Markdown 笔记\n\n- 创建时间: \(Date().description)\n\n"
        createDefaultFileIfNotExists(name: "template.md", content: mdContent.data(using: .utf8)!)
        
        // 3. json
        let jsonContent = "{\n  \"name\": \"example\",\n  \"version\": \"1.0.0\"\n}\n"
        createDefaultFileIfNotExists(name: "template.json", content: jsonContent.data(using: .utf8)!)
        
        // 4. sh
        let shContent = "#!/bin/bash\n\nset -e\n\necho \"Hello from script\"\n"
        createDefaultFileIfNotExists(name: "template.sh", content: shContent.data(using: .utf8)!)
        
        // 5. Office 模板 (有效的标准最小 OOXML 骨架，Word/Excel/PowerPoint 可直接打开且不报错)
        let docxBase64 = "UEsDBBQAAAAIAAFPFF3XeYTq8QAAALgBAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbH2QzU7DMBCE730Ky9cqccoBIZSkB36OwKE8wMreJFb9J69b2rdn00KREOVozXwz62nXB+/EHjPZGDq5qhspMOhobBg7+b55ru6koALBgIsBO3lEkut+0W6OCUkwHKiTUynpXinSE3qgOiYMrAwxeyj8zKNKoLcworppmlulYygYSlXmDNkvhGgfcYCdK+LpwMr5loyOpHg4e+e6TkJKzmoorKt9ML+Kqq+SmsmThyabaMkGqa6VzOL1jh/0lSfK1qB4g1xewLNRfcRslIl65xmu/0/649o4DFbjhZ/TUo4aiXh77+qL4sGG71+06jR8/wlQSwMEFAAAAAgAAU8UXSAbhuqyAAAALgEAAAsAAABfcmVscy8ucmVsc43Puw6CMBQG4J2naM4uBQdjDIXFmLAafICmPZRGeklbL7y9HRzEODie23fyN93TzOSOIWpnGdRlBQStcFJbxeAynDZ7IDFxK/nsLDJYMELXFs0ZZ57yTZy0jyQjNjKYUvIHSqOY0PBYOo82T0YXDE+5DIp6Lq5cId1W1Y6GTwPagpAVS3rJIPSyBjIsHv/h3ThqgUcnbgZt+vHlayPLPChMDB4uSCrf7TKzQHNKuorZvgBQSwMEFAAAAAgAAU8UXTQ6/BadAAAA1gAAABEAAAB3b3JkL2RvY3VtZW50LnhtbDWOwQ6CMBBE73xFs3cpejCG0HLzC/QDaluBhO423Sry9xYSLi8z2czsdP0vzOLrE0+ECs51A8KjJTfhoOD5uJ9uIDgbdGYm9ApWz9DrqltaR/YTPGZRGpDbRcGYc2ylZDv6YLim6LHc3pSCycWmQS6UXExkPXN5EGZ5aZqrDGZC0JUQpfVFbt3kbqIuSBuy7uTBtDPuAXkkNnUs0n9QSwECFAMUAAAACAABTxRd13mE6vEAAAC4AQAAEwAAAAAAAAAAAAAAgAEAAAAAW0NvbnRlbnRfVHlwZXNdLnhtbFBLAQIUAxQAAAAIAAFPFF0gG4bqsgAAAC4BAAALAAAAAAAAAAAAAACAASIBAABfcmVscy8ucmVsc1BLAQIUAxQAAAAIAAFPFF00OvwWnQAAANYAAAARAAAAAAAAAAAAAACAAf0BAAB3b3JkL2RvY3VtZW50LnhtbFBLBQYAAAAAAwADALkAAADJAgAAAAA="
        if let docxData = Data(base64Encoded: docxBase64) {
            createDefaultFileIfNotExists(name: "template.docx", content: docxData)
        }
        
        let xlsxBase64 = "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"
        if let xlsxData = Data(base64Encoded: xlsxBase64) {
            createDefaultFileIfNotExists(name: "template.xlsx", content: xlsxData)
        }
        
        let pptxBase64 = "UEsDBBQAAAAIAAFPFF1NR4pI7wAAAL0BAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbH2QzU7DMBCE730Ka68odsoBIZSkBwpH4FAeYOVsEgv/yd5W7dvjpCB+RDmu5puZ3W02R2fFgVI2wbewljUI8jr0xo8tvO4eq1sQmdH3aIOnFk6UYdOtmt0pUhbF7HMLE3O8UyrriRxmGSL5ogwhOeQyplFF1G84krqu6xulg2fyXPGcAd1KiGZLA+4ti4djUc67JLIZxP2ZnetawBit0chFVwff/yqqPkpkcS5MnkzMVwUAdalkFi93fFmfy4uS6Um8YOIndAVUMbKKiXKxLrj8P+yPhcMwGE190HtXLPJ7mLM/RunQ+M9TGrV8v3sHUEsDBBQAAAAIAAFPFF062VMktAAAADEBAAALAAAAX3JlbHMvLnJlbHONz80KwjAMB/D7nqLk7rp5EBG7XUTYVeYDlDbrhusHTRX39hZPTjx4TPLPL+TYPu3MHhhp8k5AXVbA0CmvJ2cEXPvzZg+MknRazt6hgAUJ2qY4XnCWKe/QOAViGXEkYEwpHDgnNaKVVPqALk8GH61MuYyGB6lu0iDfVtWOx08DmoKxFcs6LSB2ugbWLwH/4f0wTApPXt0tuvTjylciyzIaTAJCSDxEpNx8p8ssA8+P8tWnzQtQSwMEFAAAAAgAAU8UXTSir8uJAAAArwAAABQAAABwcHQvcHJlc2VudGF0aW9uLnhtbFWNQQrCMBBF9z1FmL2d6kKkNO2uILjUA4RmbAvJJGQG0dubpS4/n/feML1jMC8qsie2cGw7MMRL8juvFh73+XABI+rYu5CYLHxIYBqbIfe5kBCr00qaamHps4VNNfeIsmwUnbQpE9fvmUp0WmdZ8ZeLAU9dd8bodoaxMaZ6Jfirv4lireB/ZvwCUEsBAhQDFAAAAAgAAU8UXU1HikjvAAAAvQEAABMAAAAAAAAAAAAAAIABAAAAAFtDb250ZW50X1R5cGVzXS54bWxQSwECFAMUAAAACAABTxRdOtlTJLQAAAAxAQAACwAAAAAAAAAAAAAAgAEgAQAAX3JlbHMvLnJlbHNQSwECFAMUAAAACAABTxRdNKKvy4kAAACvAAAAFAAAAAAAAAAAAAAAgAH9AQAAcHB0L3ByZXNlbnRhdGlvbi54bWxQSwUGAAAAAAMAAwC8AAAAuAIAAAAA"
        if let pptxData = Data(base64Encoded: pptxBase64) {
            createDefaultFileIfNotExists(name: "template.pptx", content: pptxData)
        }
    }
    
    private func createDefaultFileIfNotExists(name: String, content: Data) {
        let fileURL = templatesDir.appendingPathComponent(name)
        if !fileManager.fileExists(atPath: fileURL.path) || (try? Data(contentsOf: fileURL).count) == 0 {
            fileManager.createFile(atPath: fileURL.path, contents: content)
        }
    }
    
    // MARK: - 模板获取与操作
    
    /// 获取模板对应的本地文件路径
    public func fileURL(for template: TemplateModel) -> URL? {
        guard let fileName = template.templateFileName else {
            return nil
        }
        let url = templatesDir.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }
    
    /// 获取模板内容数据
    public func templateData(for template: TemplateModel) -> Data? {
        if let url = fileURL(for: template), let data = try? Data(contentsOf: url), !data.isEmpty {
            return data
        }
        
        // 如果文件未就绪，根据扩展名提供默认兜底数据
        switch template.fileExtension.lowercased() {
        case "docx":
            return Data(base64Encoded: "UEsDBBQAAAAIAAFPFF3XeYTq8QAAALgBAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbH2QzU7DMBCE730Ky9cqccoBIZSkB36OwKE8wMreJFb9J69b2rdn00KREOVozXwz62nXB+/EHjPZGDq5qhspMOhobBg7+b55ru6koALBgIsBO3lEkut+0W6OCUkwHKiTUynpXinSE3qgOiYMrAwxeyj8zKNKoLcworppmlulYygYSlXmDNkvhGgfcYCdK+LpwMr5loyOpHg4e+e6TkJKzmoorKt9ML+Kqq+SmsmThyabaMkGqa6VzOL1jh/0lSfK1qB4g1xewLNRfcRslIl65xmu/0/649o4DFbjhZ/TUo4aiXh77+qL4sGG71+06jR8/wlQSwMEFAAAAAgAAU8UXSAbhuqyAAAALgEAAAsAAABfcmVscy8ucmVsc43Puw6CMBQG4J2naM4uBQdjDIXFmLAafICmPZRGeklbL7y9HRzEODie23fyN93TzOSOIWpnGdRlBQStcFJbxeAynDZ7IDFxK/nsLDJYMELXFs0ZZ57yTZy0jyQjNjKYUvIHSqOY0PBYOo82T0YXDE+5DIp6Lq5cId1W1Y6GTwPagpAVS3rJIPSyBjIsHv/h3ThqgUcnbgZt+vHlayPLPChMDB4uSCrf7TKzQHNKuorZvgBQSwMEFAAAAAgAAU8UXTQ6/BadAAAA1gAAABEAAAB3b3JkL2RvY3VtZW50LnhtbDWOwQ6CMBBE73xFs3cpejCG0HLzC/QDaluBhO423Sry9xYSLi8z2czsdP0vzOLrE0+ECs51A8KjJTfhoOD5uJ9uIDgbdGYm9ApWz9DrqltaR/YTPGZRGpDbRcGYc2ylZDv6YLim6LHc3pSCycWmQS6UXExkPXN5EGZ5aZqrDGZC0JUQpfVFbt3kbqIuSBuy7uTBtDPuAXkkNnUs0n9QSwECFAMUAAAACAABTxRd13mE6vEAAAC4AQAAEwAAAAAAAAAAAAAAgAEAAAAAW0NvbnRlbnRfVHlwZXNdLnhtbFBLAQIUAxQAAAAIAAFPFF0gG4bqsgAAAC4BAAALAAAAAAAAAAAAAACAASIBAABfcmVscy8ucmVsc1BLAQIUAxQAAAAIAAFPFF00OvwWnQAAANYAAAARAAAAAAAAAAAAAACAAf0BAAB3b3JkL2RvY3VtZW50LnhtbFBLBQYAAAAAAwADALkAAADJAgAAAAA=")
        case "xlsx":
            return Data(base64Encoded: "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")
        case "pptx":
            return Data(base64Encoded: "UEsDBBQAAAAIAAFPFF1NR4pI7wAAAL0BAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbH2QzU7DMBCE730Ka68odsoBIZSkBwpH4FAeYOVsEgv/yd5W7dvjpCB+RDmu5puZ3W02R2fFgVI2wbewljUI8jr0xo8tvO4eq1sQmdH3aIOnFk6UYdOtmt0pUhbF7HMLE3O8UyrriRxmGSL5ogwhOeQyplFF1G84krqu6xulg2fyXPGcAd1KiGZLA+4ti4djUc67JLIZxP2ZnetawBit0chFVwff/yqqPkpkcS5MnkzMVwUAdalkFi93fFmfy4uS6Um8YOIndAVUMbKKiXKxLrj8P+yPhcMwGE190HtXLPJ7mLM/RunQ+M9TGrV8v3sHUEsDBBQAAAAIAAFPFF062VMktAAAADEBAAALAAAAX3JlbHMvLnJlbHONz80KwjAMB/D7nqLk7rp5EBG7XUTYVeYDlDbrhusHTRX39hZPTjx4TPLPL+TYPu3MHhhp8k5AXVbA0CmvJ2cEXPvzZg+MknRazt6hgAUJ2qY4XnCWKe/QOAViGXEkYEwpHDgnNaKVVPqALk8GH61MuYyGB6lu0iDfVtWOx08DmoKxFcs6LSB2ugbWLwH/4f0wTApPXt0tuvTjylciyzIaTAJCSDxEpNx8p8ssA8+P8tWnzQtQSwMEFAAAAAgAAU8UXTSir8uJAAAArwAAABQAAABwcHQvcHJlc2VudGF0aW9uLnhtbFWNQQrCMBBF9z1FmL2d6kKkNO2uILjUA4RmbAvJJGQG0dubpS4/n/feML1jMC8qsie2cGw7MMRL8juvFh73+XABI+rYu5CYLHxIYBqbIfe5kBCr00qaamHps4VNNfeIsmwUnbQpE9fvmUp0WmdZ8ZeLAU9dd8bodoaxMaZ6Jfirv4lireB/ZvwCUEsBAhQDFAAAAAgAAU8UXU1HikjvAAAAvQEAABMAAAAAAAAAAAAAAIABAAAAAFtDb250ZW50X1R5cGVzXS54bWxQSwECFAMUAAAACAABTxRdOtlTJLQAAAAxAQAACwAAAAAAAAAAAAAAgAEgAQAAX3JlbHMvLnJlbHNQSwECFAMUAAAACAABTxRdNKKvy4kAAACvAAAAFAAAAAAAAAAAAAAAgAH9AQAAcHB0L3ByZXNlbnRhdGlvbi54bWxQSwUGAAAAAAMAAwC8AAAAuAIAAAAA")
        case "md":
            return "# 新建 Markdown 笔记\n\n".data(using: .utf8)
        case "json":
            return "{\n  \"name\": \"example\"\n}\n".data(using: .utf8)
        case "sh":
            return "#!/bin/bash\n\n".data(using: .utf8)
        default:
            return Data()
        }
    }
    
    /// 导入自定义模板文件
    public func importCustomTemplate(from sourceURL: URL, displayName: String) throws -> TemplateModel {
        ensureTemplatesDirectoryExists()
        
        let fileExt = sourceURL.pathExtension
        let uniqueID = UUID().uuidString
        let savedFileName = "\(uniqueID).\(fileExt)"
        let destinationURL = templatesDir.appendingPathComponent(savedFileName)
        
        // 复制文件
        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }
        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        
        let defaultName = sourceURL.deletingPathExtension().lastPathComponent
        
        let model = TemplateModel(
            id: uniqueID,
            name: displayName.isEmpty ? defaultName : displayName,
            defaultFileName: defaultName,
            fileExtension: fileExt,
            category: .custom,
            isBuiltIn: false,
            isEnabled: true,
            orderIndex: 999,
            systemImage: "doc.badge.plus",
            templateFileName: savedFileName
        )
        
        // 更新并保存配置
        var templates = ConfigStorage.shared.loadTemplates()
        templates.append(model)
        ConfigStorage.shared.saveTemplates(templates)
        
        return model
    }
    
    /// 删除模板
    public func deleteTemplate(_ template: TemplateModel) throws {
        if let fileName = template.templateFileName {
            let fileURL = templatesDir.appendingPathComponent(fileName)
            if fileManager.fileExists(atPath: fileURL.path) {
                try fileManager.removeItem(at: fileURL)
            }
        }
        
        var templates = ConfigStorage.shared.loadTemplates()
        templates.removeAll { $0.id == template.id }
        ConfigStorage.shared.saveTemplates(templates)
    }
}
