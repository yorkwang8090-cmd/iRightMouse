import AppKit
import FinderSync
import SwiftUI
import iRightMouseCore

public final class AppDelegate: NSObject, NSApplicationDelegate {
    public static weak var shared: AppDelegate?
    
    public func applicationDidFinishLaunching(_ notification: Notification) {
        AppDelegate.shared = self
        
        // 允许应用在前台弹出窗口
        NSApp.setActivationPolicy(.regular)
        
        // 初始化默认配置
        ConfigStorage.shared.checkAndInitializeDefaults()
        TemplateStorage.shared.setupBuiltInTemplateFilesIfNeeded()

        // Finder Sync 没有公开的编程式“启用”接口；必须由用户在系统提供的
        // 管理界面确认。使用框架 API 可适配不同 macOS 版本的设置位置。
        if !FIFinderSyncController.isExtensionEnabled {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                FIFinderSyncController.showExtensionManagementInterface()
            }
        }
        
        // 启动时聚焦主窗口
        Self.showAndFocusSettingsWindow()
    }
    
    public func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // 关闭主窗口后保持在 MenuBar 托盘常驻
        return false
    }
    
    /// 将偏好设置窗口置顶并获取焦点
    public static func showAndFocusSettingsWindow() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            for window in NSApp.windows {
                // 排除状态栏和系统无边框窗口
                if window.className != "NSStatusBarWindow" && (window.title.contains("iRightMouse") || window.canBecomeKey) {
                    window.makeKeyAndOrderFront(nil)
                    window.orderFrontRegardless()
                    window.center()
                }
            }
        }
    }
}
