import SwiftUI

enum AppPalette {
    static let accent = Color(nsColor: NSColor(name: nil) { appearance in
        let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        return dark
            ? NSColor(srgbRed: 0.43, green: 0.75, blue: 0.70, alpha: 1)
            : NSColor(srgbRed: 0.09, green: 0.40, blue: 0.37, alpha: 1)
    })
    static let surface = Color(nsColor: .textBackgroundColor)
    static let raised = Color.primary.opacity(0.045)
    static let border = Color.primary.opacity(0.12)
}

struct SectionView<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
            content
        }
    }
}

struct SectionEditor: View {
    let placeholder: String
    @Binding var text: String
    var height: CGFloat = 120
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .padding(12)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $text)
                .font(.system(size: 13, design: .monospaced))
                .lineSpacing(4)
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .padding(8)
                .frame(height: height)
        }
        .background(AppPalette.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isFocused ? AppPalette.accent : AppPalette.border, lineWidth: isFocused ? 2 : 1)
        )
    }
}

struct PathPickerField: View {
    let label: String
    let value: String
    let placeholder: String
    let icon: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
                Text(value.isEmpty ? placeholder : value)
                    .font(.system(size: 13))
                    .foregroundStyle(value.isEmpty ? .secondary : .primary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button("选择", action: action)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(!isEnabled)
                    .accessibilityLabel(label + "，选择")
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(AppPalette.raised, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppPalette.border))
        }
    }
}

struct CopyButton: View {
    let text: String
    var label: String = "复制结果"
    @State private var isCopied = false

    var body: some View {
        Button {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            isCopied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { isCopied = false }
        } label: {
            Label(isCopied ? "已复制" : label, systemImage: isCopied ? "checkmark" : "doc.on.doc")
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}

struct ResultEditor: View {
    let text: String
    var label: String = "复制结果"

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            ScrollView {
                Text(text)
                    .font(.system(size: 13, design: .monospaced))
                    .lineSpacing(4)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .frame(height: 180)
            .background(AppPalette.surface, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppPalette.border))
            CopyButton(text: text, label: label)
        }
    }
}

struct LogView: View {
    let logs: [LogItem]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(logs) { log in
                    Text(log.message)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(log.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(12)
        }
        .frame(maxHeight: 180)
        .background(AppPalette.raised, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppPalette.border))
    }
}

struct SettingsPopup: View {
    let title: String
    @Binding var text: String
    var placeholder: String = "输入模板内容，两个 %s 分别表示待翻译文本和目标语言"
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title).font(.system(size: 20, weight: .medium))
            SectionEditor(
                placeholder: placeholder,
                text: $text,
                height: 320
            )
            HStack {
                Spacer()
                Button("完成") { dismiss() }.buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 600)
    }
}

struct ProjectPicker: View {
    let rootPath: String
    @Binding var selection: String
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var projects: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("选择项目").font(.system(size: 20, weight: .medium))
            TextField("搜索项目", text: $searchText).textFieldStyle(.roundedBorder)
            if projects.isEmpty {
                ContentUnavailableView("未找到项目", systemImage: "folder")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if filteredProjects.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(groupedProjects, id: \.0) { letter, letterProjects in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(letter)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 8)
                                ForEach(letterProjects, id: \.self) { project in
                                    ProjectRow(name: project) {
                                        selection = project
                                        dismiss()
                                    }
                                }
                            }
                        }
                    }
                }
            }
            HStack {
                Spacer()
                Button("关闭") { dismiss() }.buttonStyle(.bordered)
            }
        }
        .padding(24)
        .frame(width: 520, height: 520)
        .onAppear {
            projects = FileUtil.getFirstLevelDirectories(at: rootPath).filter { project in
                let projectPath = (rootPath as NSString).appendingPathComponent(project)
                return FileUtil.findApiDir(in: projectPath) != nil
            }
        }
    }

    private var filteredProjects: [String] {
        if searchText.isEmpty { return projects }
        return projects.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    private var groupedProjects: [(String, [String])] {
        let grouped = Dictionary(grouping: filteredProjects) { String($0.prefix(1)).uppercased() }
        return grouped.map { ($0.key, $0.value.sorted()) }.sorted { $0.0 < $1.0 }
    }
}

private struct ProjectRow: View {
    let name: String
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "folder").foregroundStyle(.secondary)
                Text(name).lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 32)
            .contentShape(Rectangle())
            .background(
                isHovered ? AppPalette.raised : Color.clear,
                in: RoundedRectangle(cornerRadius: 6)
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
