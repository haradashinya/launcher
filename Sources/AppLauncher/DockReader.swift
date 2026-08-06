import AppKit

/// Reads the real macOS Dock's pinned app order (left to right) straight
/// from the com.apple.dock preferences, so index 1 always matches whatever
/// is currently leftmost in the Dock — no separate config to keep in sync.
enum DockReader {
    static func pinnedAppURLs() -> [URL] {
        guard let entries = CFPreferencesCopyValue(
            "persistent-apps" as CFString,
            "com.apple.dock" as CFString,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        ) as? [[String: Any]] else {
            return []
        }

        return entries.compactMap { entry -> URL? in
            guard let tileData = entry["tile-data"] as? [String: Any] else { return nil }

            if let bundleID = tileData["bundle-identifier"] as? String,
               let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                return url
            }
            if let fileData = tileData["file-data"] as? [String: Any],
               let urlString = fileData["_CFURLString"] as? String,
               let url = URL(string: urlString) {
                return url
            }
            return nil
        }
    }
}
