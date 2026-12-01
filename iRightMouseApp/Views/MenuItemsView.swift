import SwiftUI
import iRightMouseCore

public struct MenuItemsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    
    public var body: some View {
        HStack(spacing: 0) {
            // 左侧：菜单项管理列表
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("右键菜单项配置")
                            .font(.headline)
                        Text("勾选以在 Finder 右键中启用该功能，支持上下拖拽排序")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                List {
                    ForEach($viewModel.menuItems) { $item in
                        HStack(spacing: 12) {
                            Image(systemName: item.systemImage)
                                .font(.title3)
                                .foregroundColor(.accentColor)
                                .frame(width: 32)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.displayTitle)
                                    .font(.body)
                                    .fontWeight(.medium)
                                
                                HStack(spacing: 8) {
                                    if item.showOnContainer {
                                        Text("空白处显示")
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.blue.opacity(0.15))
                                            .foregroundColor(.blue)
                                            .cornerRadius(4)
                                    }
                                    if item.showOnItems {
                                        Text("文件选中时显示")
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.green.opacity(0.15))
                                            .foregroundColor(.green)
                                            .cornerRadius(4)
                                    }
                                }
                            }
                            
                            Spacer()
                            
                            Toggle("", isOn: $item.isEnabled)
                                .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                                .onChange(of: item.isEnabled) { _ in
                                    viewModel.saveMenuItems()
                                }
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 4)
                    }
                    .onMove(perform: viewModel.moveMenuItem)
                }
                .listStyle(InsetListStyle())
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            // 右侧：实时右键菜单渲染效果预览
            VStack(alignment: .leading, spacing: 16) {
                Text("右键效果预览")
                    .font(.headline)
                    .padding(.top, 12)
                    .padding(.horizontal, 16)
                
                VStack(alignment: .leading, spacing: 0) {
                    // 模拟 macOS 访达原生右键菜单外观
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(viewModel.menuItems.filter { $0.isEnabled }) { item in
                            if item.type == .separator {
                                Divider()
                                    .padding(.vertical, 3)
                            } else {
                                HStack(spacing: 8) {
                                    Image(systemName: item.systemImage)
                                        .font(.system(size: 13))
                                        .frame(width: 16)
                                    Text(item.displayTitle)
                                        .font(.system(size: 13))
                                    Spacer()
                                    if item.type == .newFileSubmenu || item.type == .quickJumpSubmenu || item.type == .sendToSubmenu || item.type == .copyToSubmenu {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .contentShape(Rectangle())
                            }
                        }
                    }
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.windowBackgroundColor)).shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                
                Spacer()
            }
            .frame(width: 230)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.4))
        }
    }
}
