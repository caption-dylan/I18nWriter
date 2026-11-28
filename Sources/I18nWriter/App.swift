import SwiftUI
import AppKit

@main
struct I18nWriterApp: App {
    init() {
        // Preserve user configuration when upgrading from the original bundle identifier.
        let defaults = UserDefaults.standard
        if let previous = defaults.persistentDomain(forName: "com.captain.switchNative") {
            for key in ["projectPath", "promptTemplate", "targetLanguages"] {
                if defaults.object(forKey: key) == nil, let value = previous[key] as? String {
                    defaults.set(value, forKey: key)
                }
            }
        }
    }

    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .tint(AppPalette.accent)
                .onAppear {
                    NSApp.activate(ignoringOtherApps: true)
                }
        }

        .commands {
            CommandGroup(replacing: .textEditing) {
                Button("全选") {
                    NSApp.sendAction(#selector(NSText.selectAll(_:)), to: nil, from: nil)
                }.keyboardShortcut("a", modifiers: .command)
                
                Divider()
                
                Button("剪切") {
                    NSApp.sendAction(#selector(NSText.cut(_:)), to: nil, from: nil)
                }.keyboardShortcut("x", modifiers: .command)
                
                Button("复制") {
                    NSApp.sendAction(#selector(NSText.copy(_:)), to: nil, from: nil)
                }.keyboardShortcut("c", modifiers: .command)
                
                Button("粘贴") {
                    NSApp.sendAction(#selector(NSText.paste(_:)), to: nil, from: nil)
                }.keyboardShortcut("v", modifiers: .command)
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}

