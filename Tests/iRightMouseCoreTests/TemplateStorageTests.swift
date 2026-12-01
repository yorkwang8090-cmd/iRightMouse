import XCTest
@testable import iRightMouseCore

final class TemplateStorageTests: XCTestCase {
    var tempDir: URL!
    var storage: TemplateStorage!
    
    override func setUp() {
        super.setUp()
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("TemplateStorageTests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        storage = TemplateStorage(templatesDirectory: tempDir)
    }
    
    override func tearDown() {
        if let dir = tempDir {
            try? FileManager.default.removeItem(at: dir)
        }
        super.tearDown()
    }
    
    func testBuiltInTemplatesInitialization() {
        let txtURL = tempDir.appendingPathComponent("template.txt")
        let mdURL = tempDir.appendingPathComponent("template.md")
        
        XCTAssertTrue(FileManager.default.fileExists(atPath: txtURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: mdURL.path))
    }
    
    func testImportCustomTemplate() throws {
        // 创建一个临时源文件
        let sourceFile = tempDir.appendingPathComponent("custom_source.yaml")
        let content = "version: 1\nname: test"
        try content.write(to: sourceFile, atomically: true, encoding: .utf8)
        
        let template = try storage.importCustomTemplate(from: sourceFile, displayName: "YAML 配置模板")
        
        XCTAssertEqual(template.fileExtension, "yaml")
        XCTAssertEqual(template.name, "YAML 配置模板")
        XCTAssertFalse(template.isBuiltIn)
        
        let data = storage.templateData(for: template)
        XCTAssertNotNil(data)
        let loadedContent = String(data: data!, encoding: .utf8)
        XCTAssertEqual(loadedContent, content)
    }
}
