import XCTest
@testable import iRightMouseCore

final class ActionExecutorTests: XCTestCase {
    var tempDirectoryURL: URL!
    
    override func setUp() {
        super.setUp()
        tempDirectoryURL = FileManager.default.temporaryDirectory.appendingPathComponent("iRightMouseTests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        if let dir = tempDirectoryURL {
            try? FileManager.default.removeItem(at: dir)
        }
        super.tearDown()
    }
    
    func testGenerateUniqueFileURL_WhenNoConflict() {
        let executor = ActionExecutor()
        let url = executor.generateUniqueFileURL(in: tempDirectoryURL, baseName: "新建笔记", fileExtension: "md")
        XCTAssertEqual(url.lastPathComponent, "新建笔记.md")
    }
    
    func testGenerateUniqueFileURL_WithIncrementWhenFileExists() {
        let executor = ActionExecutor()
        
        // 预先创建 "新建笔记.md"
        let firstFile = tempDirectoryURL.appendingPathComponent("新建笔记.md")
        FileManager.default.createFile(atPath: firstFile.path, contents: "test".data(using: .utf8))
        
        let secondURL = executor.generateUniqueFileURL(in: tempDirectoryURL, baseName: "新建笔记", fileExtension: "md")
        XCTAssertEqual(secondURL.lastPathComponent, "新建笔记 2.md")
        
        // 预先创建 "新建笔记 2.md"
        FileManager.default.createFile(atPath: secondURL.path, contents: "test2".data(using: .utf8))
        
        let thirdURL = executor.generateUniqueFileURL(in: tempDirectoryURL, baseName: "新建笔记", fileExtension: "md")
        XCTAssertEqual(thirdURL.lastPathComponent, "新建笔记 3.md")
    }
    
    func testGenerateUniqueFileURL_WithoutExtension() {
        let executor = ActionExecutor()
        let url = executor.generateUniqueFileURL(in: tempDirectoryURL, baseName: "README", fileExtension: "")
        XCTAssertEqual(url.lastPathComponent, "README")
    }
    
    func testClipboardHelper_Formatting() {
        let url1 = URL(fileURLWithPath: "/Users/york/Projects/Test App/main.swift")
        let url2 = URL(fileURLWithPath: "/Users/york/simple.txt")
        
        // 1. POSIX
        let posix = ClipboardHelper.formatURLs([url1, url2], style: .posix)
        XCTAssertEqual(posix, "/Users/york/Projects/Test App/main.swift\n/Users/york/simple.txt")
        
        // 2. Shell Escaped / Quoted
        let quoted = ClipboardHelper.formatURLs([url1, url2], style: .shellEscaped)
        XCTAssertEqual(quoted, "\"/Users/york/Projects/Test App/main.swift\"\n/Users/york/simple.txt")
        
        // 3. File Name
        let names = ClipboardHelper.formatURLs([url1, url2], style: .fileNameOnly)
        XCTAssertEqual(names, "main.swift\nsimple.txt")
    }
}
