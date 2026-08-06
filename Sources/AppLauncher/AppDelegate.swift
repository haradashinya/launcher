import AppKit
import os

final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let logger = Logger(subsystem: "com.furodrive.applauncher", category: "AppDelegate")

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
        hotKeyManager.registerHotKeys(count: 9, modifiers: HotKeyManager.optionModifier) { [weak self] index in
            self?.launchDockApp(at: index)
        }
        let failedIndices = hotKeyManager.failedKeyIndices
        if !failedIndices.isEmpty {
            Self.logger.error("Hotkeys failed to register for indices: \(failedIndices, privacy: .public)")
            flashStatusItemIcon()
        }
    }

    private func launchDockApp(at index: Int) {
        let apps = DockReader.pinnedAppURLs()
        guard index >= 1, index <= apps.count else {
            Self.logger.warning("No Dock app pinned at index \(index, privacy: .public)")
            flashStatusItemIcon()
            return
        }
        if !NSWorkspace.shared.open(apps[index - 1]) {
            Self.logger.error("Failed to launch \(apps[index - 1].path, privacy: .public)")
            flashStatusItemIcon()
        }
    }

    /// Briefly blinks the menu bar icon as visual feedback when a hotkey
    /// couldn't be registered or the target app couldn't be launched.
    private func flashStatusItemIcon() {
        guard let button = statusItem.button else { return }
        let blinkCount = 3
        let interval = 0.15
        for step in 0..<(blinkCount * 2) {
            DispatchQueue.main.asyncAfter(deadline: .now() + interval * Double(step)) {
                button.alphaValue = (step % 2 == 0) ? 0.15 : 1.0
            }
        }
    }
}
