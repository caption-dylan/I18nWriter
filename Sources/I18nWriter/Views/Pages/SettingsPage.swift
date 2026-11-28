import SwiftUI
import AppKit

struct SettingsPage: View {
    @AppStorage("projectPath") private var projectPath = ""
    @AppStorage("promptTemplate") private var promptTemplate = ""
    @AppStorage("targetLanguages") private var targetLanguages = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SectionView(title: "项目目录") {
                    PathPickerField(
                        label: "项目根目录",
                        value: projectPath,
                        placeholder: "选择项目所在目录",
                        icon: "folder",
                        isEnabled: true,
                        action: selectPath
                    )
                }

                SectionView(title: "设置模板") {
                    SectionEditor(
                        placeholder: "输入模板内容，两个 %s 分别表示待翻译文本和目标语言",
                        text: $promptTemplate,
                        height: 200
                    )
                }

                SectionView(title: "设置语言") {
                    SectionEditor(
                        placeholder: "输入语言名称与代码的 JSON 配置",
                        text: $targetLanguages,
                        height: 240
                    )
                }

                Text("设置自动保存，两个翻译页面共用模板和语言配置。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: 1120, alignment: .leading)
            .padding(24)
        }
    }

    private func selectPath() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        if !projectPath.isEmpty {
            panel.directoryURL = URL(fileURLWithPath: projectPath, isDirectory: true)
        }
        if panel.runModal() == .OK, let url = panel.url {
            projectPath = url.path
        }
    }
}
