import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var hotKeyManager: HotKeyManager!

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupHotKeys()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: "App Launcher")

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit App Launcher", action: #selector(quit), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }

    private func setupHotKeys() {
        hotKeyManager = HotKeyManager()
        hotKeyManager.registerHotKeys(count: 9, modifiers: HotKeyManager.optionModifier) { index in
            AppDelegate.launchDockApp(at: index)
        }
    }

    private static func launchDockApp(at index: Int) {
        let apps = DockReader.pinnedAppURLs()
        guard index >= 1, index <= apps.count else { return }
        NSWorkspace.shared.open(apps[index - 1])
    }
}
