import SwiftUI
import iRightMouseCore

public struct TemplatesManagerView: View {
    @ObservedObject var viewModel: SettingsViewModel
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("文件模板管理")
                        .font(.headline)
                    Text("管理在 Finder 右键「新建文件」中展示的模板，可自由导入任意格式自定义模板")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                
                Button(action: {
                    viewModel.openTemplatesDirectoryInFinder()
                }) {
                    Label("在访达中打开模板目录", systemImage: "folder")
                }
                
                Button(action: {
                    viewModel.importCustomTemplate()
                }) {
                    Label("导入自定义模板", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal)
            .padding(.top, 12)
            
            List {
                ForEach($viewModel.templates) { $template in
                    HStack(spacing: 12) {
                        Image(systemName: template.systemImage)
                            .font(.title3)
                            .foregroundColor(.accentColor)
                            .frame(width: 32)
                        
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(template.name)
                                    .font(.body)
                                    .fontWeight(.medium)
                                
                                if template.isBuiltIn {
                                    Text("内置")
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1)
                                        .background(Color.secondary.opacity(0.15))
                                        .cornerRadius(4)
                                } else {
                                    Text("自定义")
                                        .font(.caption2)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1)
                                        .background(Color.orange.opacity(0.15))
                                        .foregroundColor(.orange)
                                        .cornerRadius(4)
                                }
                            }
                            
                            HStack(spacing: 8) {
                                Text("默认名称: \(template.fullDefaultFileName)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("•")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(template.category.rawValue)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $template.isEnabled)
                            .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                            .onChange(of: template.isEnabled) { _ in
                                viewModel.saveTemplates()
                            }
                    }
                    .padding(.vertical, 6)
                }
                .onDelete(perform: viewModel.deleteTemplate)
            }
            .listStyle(InsetListStyle())
        }
    }
}
