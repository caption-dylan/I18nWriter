import SwiftUI

struct InternationalizationPage: View {
    @AppStorage("projectPath") private var projectPath: String = ""
    @State private var projectName: String = ""
    @AppStorage("promptTemplate") private var promptTemplate: String = ""
    @AppStorage("targetLanguages") private var targetLanguages: String = ""
    
    @State private var contentInput: String = ""
    @State private var generatedPrompt: String = ""
    @State private var translationInput: String = ""
    @State private var logs: [LogItem] = []
    @State private var isApplying = false
    
    @State private var showProjectPopup = false
    @State private var showTemplatePopup = false
    @State private var showLangsPopup = false
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                SectionView(title: "基础配置") {
                    HStack(alignment: .top, spacing: 12) {
                        PathPickerField(
                            label: "项目目录",
                            value: projectPath,
                            placeholder: "选择项目所在目录",
                            icon: "folder",
                            isEnabled: true,
                            action: selectPath
                        )
                        PathPickerField(
                            label: "项目",
                            value: projectName,
                            placeholder: "选择项目",
                            icon: "folder.closed",
                            isEnabled: !projectPath.isEmpty,
                            action: { showProjectPopup = true }
                        )
                    }
                }
                
                SectionView(title: "翻译内容") {
                    SectionEditor(placeholder: "粘贴待翻译的键值或枚举内容", text: $contentInput, height: 144)
                }
                
                HStack(spacing: 8) {
                    Button(action: generatePrompt) {
                        Label("生成提示词", systemImage: "text.alignleft")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
                    
                    Button(action: { showTemplatePopup = true }) {
                        Label("设置模板", systemImage: "text.quote")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
                    
                    Button(action: { showLangsPopup = true }) {
                        Label("设置语言", systemImage: "globe")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
                }
                
                if !generatedPrompt.isEmpty {
                    SectionView(title: "生成的提示词") {
                        ResultEditor(text: generatedPrompt)
                    }
                }
                
                SectionView(title: "应用翻译") {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionEditor(placeholder: "粘贴翻译后的 JSON 结果", text: $translationInput, height: 144)
                        
                        HStack(spacing: 8) {
                            Button(action: applyTranslation) {
                                if isApplying {
                                    ProgressView().controlSize(.small).padding(.trailing, 5)
                                    Text("处理中...")
                                } else {
                                    Label("应用到文件", systemImage: "arrow.right.doc.on.clipboard")
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.regular)
                            .disabled(isApplying)
                            
                            Button(action: { logs = [] }) {
                                Label("清空日志", systemImage: "xmark.circle")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.regular)
                            .disabled(logs.isEmpty)
                            
                            Button(action: {
                                projectName = ""
                                contentInput = ""
                                generatedPrompt = ""
                                translationInput = ""
                                logs = []
                            }) {
                                Label("全部重置", systemImage: "trash")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.regular)
                            .disabled(isApplying)
                        }
                    }
                }
                
                if !logs.isEmpty {
                    SectionView(title: "执行日志") {
                        LogView(logs: logs)
                    }
                }
            }
            .frame(maxWidth: 1120, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
            .padding(.top, 24)
        }
        .sheet(isPresented: $showProjectPopup) { ProjectPicker(rootPath: projectPath, selection: $projectName) }
        .sheet(isPresented: $showTemplatePopup) { SettingsPopup(title: "编辑提示词模板", text: $promptTemplate) }
        .sheet(isPresented: $showLangsPopup) {
            SettingsPopup(title: "编辑目标语言 (JSON)", text: $targetLanguages, placeholder: "输入语言名称与代码的 JSON 配置")
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("提示"), message: Text(alertMessage), dismissButton: .default(Text("确定")))
        }
    }
    
    private func selectPath() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        if panel.runModal() == .OK { projectPath = panel.url?.path ?? "" }
    }
    
    private func generatePrompt() {
        if projectPath.isEmpty {
            alertMessage = "请先选择项目路径"
            showAlert = true
            return
        }
        if projectName.isEmpty {
            alertMessage = "请先选择项目名称"
            showAlert = true
            return
        }
        if contentInput.isEmpty {
            alertMessage = "请输入翻译内容"
            showAlert = true
            return
        }
        let path = FileUtil.getPromptWordPath(basePath: projectPath, projectName: projectName)
        let mapFiles = FileUtil.getPropertiesFiles(at: path)
        let formattedContent = FileUtil.parseEnumToString(input: contentInput)
        var langList: [String] = []
        if let data = targetLanguages.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: [String]] {
            for fileName in mapFiles.keys {
                let langKey = fileName.replacingOccurrences(of: "message_", with: "").replacingOccurrences(of: ".properties", with: "").replacingOccurrences(of: "_", with: "-")
                for (name, codes) in json { if codes.contains(langKey) { langList.append(name); break } }
            }
        }
        let finalLangs = langList.isEmpty ? "常见多国语言" : langList.joined(separator: "、")
        let processedTemplate = promptTemplate.isEmpty ? "%@\n\n请将以上内容翻译为: %@" : promptTemplate.replacingOccurrences(of: "%s", with: "%@")
        generatedPrompt = String(format: processedTemplate, formattedContent, finalLangs)
    }
    
    private func applyTranslation() {
        if projectPath.isEmpty {
            alertMessage = "请先选择项目路径"
            showAlert = true
            return
        }
        if projectName.isEmpty {
            alertMessage = "请先选择项目名称"
            showAlert = true
            return
        }
        if translationInput.isEmpty {
            alertMessage = "请输入翻译结果 (JSON)"
            showAlert = true
            return
        }
        
        isApplying = true
        logs = []
        addLog("开始处理翻译数据...", color: .blue)
        
        let capturedTranslation = translationInput
        let capturedProjectPath = projectPath
        let capturedProjectName = projectName
        let capturedLangsConfig = targetLanguages
        
        DispatchQueue.global(qos: .userInitiated).async {
            struct TranslationEntry: Codable {
                let key: String
                let value: [String: String]
            }
            
            do {
                guard let jsonData = capturedTranslation.data(using: .utf8) else { throw AppError("字符编码错误") }
                let entries = try JSONDecoder().decode([TranslationEntry].self, from: jsonData)
                
                addLog("成功解析到 \(entries.count) 条翻译项", color: .blue)
                
                // Validate duplicate keys
                var encounteredKeys = Set<String>()
                for entry in entries {
                    if encounteredKeys.contains(entry.key) {
                        addLog("解析中断：JSON 中发现重复的 Key [\(entry.key)]", color: .red)
                        DispatchQueue.main.async { isApplying = false }
                        return
                    }
                    encounteredKeys.insert(entry.key)
                }
                
                let i18nPath = FileUtil.getPromptWordPath(basePath: capturedProjectPath, projectName: capturedProjectName)
                let propertiesFiles = FileUtil.getPropertiesFiles(at: i18nPath)
                
                if propertiesFiles.isEmpty {
                    addLog("错误：在路径下未找到任何 .properties 文件", color: .red)
                    DispatchQueue.main.async { isApplying = false }
                    return
                }
                
                guard let configData = capturedLangsConfig.data(using: .utf8),
                      let targetData = try JSONSerialization.jsonObject(with: configData) as? [String: [String]] else {
                    throw AppError("目标语言配置 (JSON) 格式错误，请检查设置")
                }
                
                var appendedFiles: [String: [String]] = [:]
                var hasKeyFiles: [String: [String]] = [:]
                var missingLangs: Set<String> = []
                
                for entry in entries {
                    for (langName, message) in entry.value {
                        guard let codes = targetData[langName] else {
                            missingLangs.insert(langName)
                            continue
                        }
                        
                        for code in codes {
                            let fileName = "message_" + code.replacingOccurrences(of: "-", with: "_") + ".properties"
                            guard let propPath = propertiesFiles[fileName] else { continue }
                            
                            let fileContent = (try? String(contentsOfFile: propPath, encoding: .utf8)) ?? ""
                            if fileContent.contains("\(entry.key)=") {
                                hasKeyFiles[entry.key, default: []].append(fileName)
                                continue
                            }
                            
                            let encoded = message.toUnicodeEscaped()
                            try FileUtil.appendToFile(at: propPath, content: "\n\(entry.key)=\(encoded)")
                            appendedFiles[entry.key, default: []].append(fileName)
                        }
                    }
                }
                
                DispatchQueue.main.async {
                    if !missingLangs.isEmpty {
                        addLog("提醒：以下语言在配置中未定义，已跳过: \(missingLangs.joined(separator: ", "))", color: .gray)
                    }
                    
                    if !appendedFiles.isEmpty {
                        addLog("---- 写入成功 ----", color: .green)
                        for (key, files) in appendedFiles {
                            addLog("Key: \(key) -> [\(files.joined(separator: ", "))]", color: .green)
                        }
                    }
                    
                    if !hasKeyFiles.isEmpty {
                        addLog("---- 以下 Key 已存在，跳过追加 ----", color: .orange)
                        for (key, files) in hasKeyFiles {
                            addLog("Key: \(key) -> [\(files.joined(separator: ", "))]", color: .orange)
                        }
                    }
                    
                    if appendedFiles.isEmpty && hasKeyFiles.isEmpty {
                        addLog("未执行任何写入动作，请检查 JSON 中的语言名称是否与设置一致", color: .orange)
                    }
                    
                    isApplying = false
                    addLog("处理完成", color: .blue)
                }
                
            } catch {
                addLog("执行失败: \(error.localizedDescription)", color: .red)
                DispatchQueue.main.async { isApplying = false }
            }
        }
    }
    
    private func addLog(_ msg: String, color: Color) {
        DispatchQueue.main.async {
            logs.append(LogItem(message: msg, color: color))
        }
    }
}

