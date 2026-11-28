import Foundation

struct FileUtil {
    static func getFirstLevelDirectories(at path: String) -> [String] {
        let url = URL(fileURLWithPath: path)
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles)
            let directories = contents.filter { url in
                let values = try? url.resourceValues(forKeys: [.isDirectoryKey])
                return values?.isDirectory == true
            }
            let names = directories.map { $0.lastPathComponent }
            return names.sorted { $0.lowercased() < $1.lowercased() }
        } catch {
            return []
        }
    }
    
    static func findApiDir(in rootDir: String) -> String? {
        guard let name = getFirstLevelDirectories(at: rootDir).first(where: { name in
            let lowercasedName = name.lowercased()
            return lowercasedName.hasSuffix("-api") && !lowercasedName.contains("admin")
        }) else { return nil }
        return (rootDir as NSString).appendingPathComponent(name)
    }
    
    static func getPromptWordPath(basePath: String, projectName: String) -> String {
        let fullPath = (basePath as NSString).appendingPathComponent(projectName)
        var apiDir = ""
        
        if !projectName.isEmpty {
            apiDir = findApiDir(in: fullPath) ?? fullPath
        } else {
            apiDir = fullPath
        }
        
        let renrenApiDir = (apiDir as NSString).appendingPathComponent("renren-api")
        var finalApiDir = apiDir
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: renrenApiDir, isDirectory: &isDir), isDir.boolValue {
            finalApiDir = renrenApiDir
        }
        
        return (finalApiDir as NSString).appendingPathComponent("src/main/resources/i18n")
    }
    
    static func getPropertiesFiles(at path: String) -> [String: String] {
        let url = URL(fileURLWithPath: path)
        var result: [String: String] = [:]
        
        let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
        while let fileURL = enumerator?.nextObject() as? URL {
            if fileURL.pathExtension == "properties" && fileURL.lastPathComponent != "message.properties" {
                result[fileURL.lastPathComponent] = fileURL.path
            }
        }
        return result
    }
    
    static func appendToFile(at path: String, content: String) throws {
        let fileURL = URL(fileURLWithPath: path)
        if !FileManager.default.fileExists(atPath: path) {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
        } else {
            let fileHandle = try FileHandle(forWritingTo: fileURL)
            fileHandle.seekToEndOfFile()
            if let data = content.data(using: .utf8) {
                fileHandle.write(data)
            }
            fileHandle.closeFile()
        }
    }
    
    static func parseEnumToString(input: String) -> String {
        let pattern = #"(\w+)\(\d+,\s*"([^"]+)"\)"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let nsString = input as NSString
        let matches = regex?.matches(in: input, options: [], range: NSRange(location: 0, length: nsString.length)) ?? []
        
        let parts = matches.compactMap { match -> String? in
            if match.numberOfRanges == 3 {
                let key = nsString.substring(with: match.range(at: 1))
                let value = nsString.substring(with: match.range(at: 2))
                return "\(key)=\(value)"
            }
            return nil
        }
        
        return parts.joined(separator: "、")
    }
}

extension String {
    func toUnicodeEscaped() -> String {
        var result = ""
        for char in self {
            if char.isASCII {
                result.append(char)
            } else {
                for codeUnit in char.utf16 {
                    result.append(String(format: "\\u%04X", codeUnit))
                }
            }
        }
        return result
    }
}
