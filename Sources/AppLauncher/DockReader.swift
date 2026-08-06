import AppKit
import os

/// Reads the real macOS Dock's pinned app order (left to right) straight
/// from the com.apple.dock preferences, so index 1 always matches whatever
/// is currently leftmost in the Dock — no separate config to keep in sync.
enum DockReader {
    private static let logger = Logger(subsystem: "com.furodrive.applauncher", category: "DockReader")

    static func pinnedAppURLs() -> [URL] {
        guard let entries = CFPreferencesCopyValue(
            "persistent-apps" as CFString,
            "com.apple.dock" as CFString,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        ) as? [[String: Any]] else {
            logger.warning("Could not read com.apple.dock persistent-apps preference")
            return []
        }

        return entries.compactMap { entry -> URL? in
            guard let tileData = entry["tile-data"] as? [String: Any] else {
                logger.debug("Skipping Dock entry with no tile-data")
                return nil
            }

            if let bundleID = tileData["bundle-identifier"] as? String {
                if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                    return url
                }
                logger.warning("No installed app found for bundle identifier \(bundleID, privacy: .public)")
                return nil
            }
            if let fileData = tileData["file-data"] as? [String: Any],
               let urlString = fileData["_CFURLString"] as? String {
                guard let url = URL(string: urlString) else {
                    logger.warning("Could not parse file-data URL string: \(urlString, privacy: .public)")
                    return nil
                }
                return url
            }
            logger.debug("Skipping Dock entry with unrecognized tile-data format: \(Array(tileData.keys).joined(separator: ", "), privacy: .public)")
            return nil
        }
    }
}
