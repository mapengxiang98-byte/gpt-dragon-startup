import AppKit

final class LauncherDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let target = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.openai.codex") else {
            fail("没有找到 ChatGPT / Codex。请先安装桌面应用。"); return
        }
        let helper = Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("GPTDragonStartup.app")
        guard FileManager.default.fileExists(atPath: helper.path) else {
            fail("缺少 GPTDragonStartup.app，请重新安装。"); return
        }
        let targetConfig = NSWorkspace.OpenConfiguration()
        targetConfig.activates = true
        NSWorkspace.shared.openApplication(at: target, configuration: targetConfig) { _, error in
            DispatchQueue.main.async {
                if let error { self.fail(error.localizedDescription); return }
                if !CommandLine.arguments.contains("--settings"),
                   !NSRunningApplication.runningApplications(withBundleIdentifier: "io.github.mapengxiang98-byte.gpt-dragon-startup").isEmpty {
                    NSApp.terminate(nil); return
                }
                let helperConfig = NSWorkspace.OpenConfiguration()
                helperConfig.activates = false
                helperConfig.arguments = ["--bound-session"]
                if CommandLine.arguments.contains("--settings") { helperConfig.arguments.append("--settings") }
                NSWorkspace.shared.openApplication(at: helper, configuration: helperConfig) { _, error in
                    DispatchQueue.main.async {
                        if let error { self.fail(error.localizedDescription) }
                        else { NSApp.terminate(nil) }
                    }
                }
            }
        }
    }
    func fail(_ message: String) {
        let alert = NSAlert(); alert.messageText = "GPT Dragon Startup"; alert.informativeText = message
        alert.runModal(); NSApp.terminate(nil)
    }
}
let app = NSApplication.shared
let delegate = LauncherDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
