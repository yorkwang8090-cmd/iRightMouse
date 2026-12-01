import XCTest
@testable import iRightMouseCore

final class ConfigStorageTests: XCTestCase {
    var tempDir: URL!
    var testStorage: ConfigStorage!
    
    override func setUp() {
        super.setUp()
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("ConfigStorageTests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        testStorage = ConfigStorage(configDirectoryURL: tempDir)
    }
    
    override func tearDown() {
        if let dir = tempDir {
            try? FileManager.default.removeItem(at: dir)
        }
        super.tearDown()
    }
    
    func testInitialDefaults() {
        let menuItems = testStorage.loadMenuItems()
        XCTAssertFalse(menuItems.isEmpty)
        XCTAssertTrue(menuItems.contains { $0.type == .newFileSubmenu })
        
        let templates = testStorage.loadTemplates()
        XCTAssertFalse(templates.isEmpty)
        XCTAssertTrue(templates.contains { $0.fileExtension == "txt" })
        
        let terminals = testStorage.loadTerminalApps()
        XCTAssertFalse(terminals.isEmpty)
    }
    
    func testSaveAndLoadMenuItems() {
        var items = testStorage.loadMenuItems()
        items[0].customTitle = "自定义新建"
        items[0].isEnabled = false
        
        testStorage.saveMenuItems(items)
        
        let reloaded = testStorage.loadMenuItems()
        XCTAssertEqual(reloaded[0].displayTitle, "自定义新建")
        XCTAssertFalse(reloaded[0].isEnabled)
    }
    
    func testSaveAndLoadTemplates() {
        let newTemplate = TemplateModel(
            name: "测试模板",
            defaultFileName: "test",
            fileExtension: "custom",
            category: .custom
        )
        
        var templates = testStorage.loadTemplates()
        templates.append(newTemplate)
        testStorage.saveTemplates(templates)
        
        let reloaded = testStorage.loadTemplates()
        XCTAssertTrue(reloaded.contains { $0.name == "测试模板" && $0.fileExtension == "custom" })
    }
}
