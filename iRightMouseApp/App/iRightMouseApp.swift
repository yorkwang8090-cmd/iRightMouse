import SwiftUI
import FinderSync
import iRightMouseCore

@main
struct iRightMouseApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.openWindow) private var openWindow
    
    var body: some Scene {
        // 主偏好设置窗口
        Window("iRightMouse 偏好设置", id: "settings-window") {
            SettingsView()
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 820, height: 560)
        
        // 顶部状态栏托盘常驻图标 (MenuBar Extra)
        MenuBarExtra("iRightMouse", systemImage: "cursorarrow.rays") {
            Button("偏好设置...") {
                openWindow(id: "settings-window")
                AppDelegate.showAndFocusSettingsWindow()
            }
            .keyboardShortcut(",", modifiers: .command)
            
            Divider()
            
            Button("在访达中打开模板目录") {
                NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: AppConstants.templatesDirectoryURL.path)
            }
            
            Button("扩展权限指引") {
                FIFinderSyncController.showExtensionManagementInterface()
            }
            
            Divider()
            
            Button("退出 iRightMouse") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}
