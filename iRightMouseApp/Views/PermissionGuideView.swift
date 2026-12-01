import SwiftUI

public struct PermissionGuideView: View {
    @ObservedObject var viewModel: SettingsViewModel
    
    public var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)
                .padding(.top, 24)
            
            VStack(spacing: 8) {
                Text("开启访达 (Finder) 扩展权限")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("为了让超级右键在访达中显示菜单，需要您在 macOS 系统设置中允许开启扩展。")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 500)
            }

            Label(
                viewModel.isExtensionEnabled ? "Finder 扩展已启用" : "Finder 扩展尚未启用",
                systemImage: viewModel.isExtensionEnabled ? "checkmark.circle.fill" : "exclamationmark.triangle.fill"
            )
            .foregroundColor(viewModel.isExtensionEnabled ? .green : .orange)
            .font(.headline)
            
            // 操作步骤卡片
            VStack(alignment: .leading, spacing: 14) {
                StepRow(
                    stepNumber: "1",
                    title: "打开系统设置面板",
                    detail: "点击下方按钮，系统会打开此 Finder 扩展对应的正确设置页面。"
                )
                
                StepRow(
                    stepNumber: "2",
                    title: "找到「访达扩展 (Finder Extensions)」",
                    detail: "在列表中点击「已添加的扩展」或「访达扩展」分类。"
                )
                
                StepRow(
                    stepNumber: "3",
                    title: "勾选启用「iRightMouse Finder 扩展」",
                    detail: "开启开关后，返回访达点击右键即可享受超级右键全部功能。"
                )
            }
            .padding(18)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
            .frame(maxWidth: 520)
            
            Button(action: {
                viewModel.openSystemExtensionPreferences()
            }) {
                Label("打开系统扩展设置", systemImage: "arrow.up.forward.app")
                    .font(.headline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button("刷新启用状态") {
                viewModel.refreshExtensionStatus()
            }
            .buttonStyle(.borderless)
            
            Spacer()
        }
        .padding()
    }
}

private struct StepRow: View {
    let stepNumber: String
    let title: String
    let detail: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(stepNumber)
                .font(.callout)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.accentColor))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                Text(detail)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
