import SwiftUI
import iRightMouseCore

public struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    
    public var body: some View {
        NavigationSplitView {
            List(SettingsViewModel.SettingsTab.allCases, selection: $viewModel.selectedTab) { tab in
                NavigationLink(value: tab) {
                    Label(tab.rawValue, systemImage: tab.iconName)
                }
            }
            .navigationSplitViewColumnWidth(min: 190, ideal: 200, max: 240)
            .listStyle(SidebarListStyle())
        } detail: {
            ZStack(alignment: .bottom) {
                Group {
                    switch viewModel.selectedTab {
                    case .menuItems:
                        MenuItemsView(viewModel: viewModel)
                    case .templates:
                        TemplatesManagerView(viewModel: viewModel)
                    case .quickAccess:
                        QuickAccessView(viewModel: viewModel)
                    case .permission:
                        PermissionGuideView(viewModel: viewModel)
                    case .about:
                        AboutView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // 底部状态提示条
                if let message = viewModel.statusMessage {
                    Text(message)
                        .font(.footnote)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .shadow(radius: 4)
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.easeInOut, value: viewModel.statusMessage)
                }
            }
        }
        .frame(minWidth: 860, minHeight: 560)
    }
}

public struct AboutView: View {
    public var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cursorarrow.rays")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)
                .padding(.top, 40)
            
            Text("iRightMouse (超级右键)")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Version 1.0.0 (Build 1)")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("一款原生、高效、易用的 macOS 访达右键增强工具。")
                .font(.body)
                .foregroundColor(.secondary)
            
            Divider()
                .frame(maxWidth: 360)
                .padding(.vertical, 8)
            
            VStack(spacing: 6) {
                Text("基于 Apple 原生 Finder Sync Extension 框架开发")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("支持 Apple Silicon & Intel 架构")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
    }
}
