import AppKit
import ServiceManagement

enum LoginItem {
    static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    static func set(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            SMAppService.openSystemSettingsLoginItems() // let the user approve it there
        }
    }

    /// Asks once, on the first launch of the bundled app.
    @MainActor static func askOnFirstLaunch(appName: String) {
        let defaults = UserDefaults.standard
        guard Bundle.main.bundleIdentifier != nil, !defaults.bool(forKey: "askedOpenAtLogin") else { return }
        defaults.set(true, forKey: "askedOpenAtLogin")
        NSApp.activate()
        let alert = NSAlert()
        alert.messageText = "Open \(appName) when you log in?"
        alert.informativeText = "You can change this later in its menu."
        alert.addButton(withTitle: "Open at Login")
        alert.addButton(withTitle: "Not Now")
        if alert.runModal() == .alertFirstButtonReturn { set(true) }
    }
}
