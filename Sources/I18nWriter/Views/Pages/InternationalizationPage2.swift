import SwiftUI

struct InternationalizationPage2: View {
    @State private var messageInput: String = ""
    @State private var toTxtResult: String = ""
    @State private var ttInput: String = ""
    @State private var toPropResult: String = ""
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    SectionView(title: "基础数据 · message_zh_CN.properties") {
                        SectionEditor(placeholder: "粘贴 message_zh_CN.properties 内容", text: $messageInput, height: 160)
                            .id("top")
                    }
                    
                    SectionView(title: "1. 提取配置值") {
                        VStack(alignment: .leading, spacing: 12) {
                            Button(action: processToTxt) {
                                Label("执行提取", systemImage: "doc.text.magnifyingglass")
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.regular)
                            
                            if !toTxtResult.isEmpty {
                                Text("提取结果 · 可翻译内容")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.secondary)
                                ResultEditor(text: toTxtResult, label: "复制内容")
                            }
                        }
                    }
                    
                    SectionView(title: "2. 生成翻译文件") {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionEditor(placeholder: "粘贴翻译后的内容", text: $ttInput, height: 160)
                            
                            Button(action: processToProperties) {
                                Label("合成本地化文件", systemImage: "doc.text")
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.regular)
                            
                            if !toPropResult.isEmpty {
                                Text("合成结果 · .properties")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.secondary)
                                ResultEditor(text: toPropResult, label: "复制内容")
                            }
                        }
                        .id("bottom")
                    }
                }
                .frame(maxWidth: 1120, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .padding(.top, 24)
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 8) {
                    Button {
                        messageInput = ""; toTxtResult = ""; ttInput = ""; toPropResult = ""
                    } label: {
                        Label("全部重置", systemImage: "trash")
                    }
                    .disabled(messageInput.isEmpty && toTxtResult.isEmpty && ttInput.isEmpty && toPropResult.isEmpty)
                    Button {
                        ttInput = ""; toPropResult = ""
                    } label: {
                        Label("清空译文", systemImage: "eraser")
                    }
                    .disabled(ttInput.isEmpty && toPropResult.isEmpty)
                    Spacer()
                    Button {
                        proxy.scrollTo("top", anchor: .top)
                    } label: {
                        Label("顶部", systemImage: "arrow.up")
                    }
                    Button {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    } label: {
                        Label("合成", systemImage: "arrow.down")
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .background(Color(nsColor: .windowBackgroundColor))
                .overlay(alignment: .top) { AppPalette.border.frame(height: 1) }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("提示"), message: Text(alertMessage), dismissButton: .default(Text("确定")))
        }
    }
    
    private func processToTxt() {
        if messageInput.isEmpty {
            alertMessage = "请输入基础数据 (properties内容)"
            showAlert = true
            return
        }
        let lines = messageInput.components(separatedBy: .newlines)
        var resultLines: [String] = []
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                resultLines.append("")
                continue
            }
            if let index = trimmed.firstIndex(of: "=") {
                let value = String(trimmed[trimmed.index(after: index)...])
                resultLines.append(value)
            } else {
                resultLines.append(trimmed)
            }
        }
        toTxtResult = resultLines.joined(separator: "\n")
    }
    
    private func processToProperties() {
        if messageInput.isEmpty {
            alertMessage = "请输入基础数据"
            showAlert = true
            return
        }
        if ttInput.isEmpty {
            alertMessage = "请输入翻译后的文本内容"
            showAlert = true
            return
        }
        let msgLines = messageInput.components(separatedBy: .newlines)
        let ttLines = ttInput.components(separatedBy: .newlines)
        var resultLines: [String] = []
        
        for (i, line) in msgLines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            let translation = i < ttLines.count ? ttLines[i].trimmingCharacters(in: .whitespacesAndNewlines) : ""
            
            if trimmed.isEmpty {
                resultLines.append("")
                continue
            }
            if let index = trimmed.firstIndex(of: "=") {
                let key = String(trimmed[..<index])
                resultLines.append("\(key)=\(translation)")
            } else {
                resultLines.append(trimmed)
            }
        }
        toPropResult = resultLines.joined(separator: "\n")
    }
    
    private func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
