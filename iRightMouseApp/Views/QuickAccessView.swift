import SwiftUI
import iRightMouseCore

public struct QuickAccessView: View {
    @ObservedObject var viewModel: SettingsViewModel
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // MARK: - 1. 常用目录管理
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("常用目录 (Quick Jump & Send To)")
                                .font(.headline)
                            Text("用于右键「快速访问」以及「移动到/复制到」的目标目录")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button(action: {
                            viewModel.addQuickPath()
                        }) {
                            Label("添加文件夹", systemImage: "folder.badge.plus")
                        }
                    }
                    
                    VStack(spacing: 8) {
                        ForEach(viewModel.quickPaths) { item in
                            HStack(spacing: 12) {
                                Image(systemName: item.systemImage)
                                    .foregroundColor(.accentColor)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.body)
                                        .fontWeight(.medium)
                                    Text(item.path)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                
                                Spacer()
                                
                                Button(action: {
                                    if let idx = viewModel.quickPaths.firstIndex(where: { $0.id == item.id }) {
                                        viewModel.deleteQuickPath(at: IndexSet(integer: idx))
                                    }
                                }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(10)
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(8)
                        }
                    }
                }
                
                Divider()
                
                // MARK: - 2. 终端工具配置
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("终端工具配置 (Terminal)")
                            .font(.headline)
                        Text("选择在 Finder 右键中使用的默认终端及展示列表")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(spacing: 8) {
                        ForEach(viewModel.terminalApps) { app in
                            HStack(spacing: 12) {
                                Image(systemName: "terminal")
                                    .foregroundColor(.accentColor)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(app.name)
                                            .font(.body)
                                            .fontWeight(.medium)
                                        
                                        if app.isDefault {
                                            Text("默认")
                                                .font(.caption2)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 1)
                                                .background(Color.blue.opacity(0.15))
                                                .foregroundColor(.blue)
                                                .cornerRadius(4)
                                        }
                                    }
                                    Text(app.bundleIdentifier)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if !app.isDefault {
                                    Button("设为默认") {
                                        viewModel.setDefaultTerminal(id: app.id)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                            .padding(10)
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(8)
                        }
                    }
                }
                
                Divider()
                
                // MARK: - 3. 代码与文本编辑器
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("代码与文本编辑器 (Code Editors)")
                            .font(.headline)
                        Text("选择在右键菜单「在编辑器中打开」关联的编辑器")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(spacing: 8) {
                        ForEach(viewModel.editorApps) { app in
                            HStack(spacing: 12) {
                                Image(systemName: "chevron.left.forwardslash.chevron.right")
                                    .foregroundColor(.accentColor)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(app.name)
                                            .font(.body)
                                            .fontWeight(.medium)
                                        
                                        if app.isDefault {
                                            Text("默认")
                                                .font(.caption2)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 1)
                                                .background(Color.green.opacity(0.15))
                                                .foregroundColor(.green)
                                                .cornerRadius(4)
                                        }
                                    }
                                    Text(app.bundleIdentifier)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if !app.isDefault {
                                    Button("设为默认") {
                                        viewModel.setDefaultEditor(id: app.id)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                            .padding(10)
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()
        }
    }
}
