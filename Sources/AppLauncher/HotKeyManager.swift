import Carbon
import AppKit
import os

/// Registers system-wide Option+1...Option+9 hotkeys via Carbon's
/// RegisterEventHotKey. Unlike NSEvent global monitors, this does not
/// require the Input Monitoring / Accessibility permission prompt.
final class HotKeyManager {
    typealias Handler = (Int) -> Void

    static let optionModifier: UInt32 = UInt32(optionKey)

    private static let logger = Logger(subsystem: "com.furodrive.applauncher", category: "HotKeyManager")

    private var hotKeyRefs: [EventHotKeyRef] = []
    private var eventHandlerRef: EventHandlerRef?
    private var handler: Handler?

    /// 1-based hotkey indices that failed to register (e.g. because another
    /// app already claimed that Option+digit combination).
    private(set) var failedKeyIndices: [Int] = []

    private static let keyCodes: [Int] = [
        kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
        kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9
    ]

    private static let signature: OSType = "ALC1".utf8.reduce(OSType(0)) { ($0 << 8) | OSType($1) }

    func registerHotKeys(count: Int, modifiers: UInt32, handler: @escaping Handler) {
        self.handler = handler

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        InstallEventHandler(GetApplicationEventTarget(), { (_, event, userData) -> OSStatus in
            guard let event = event, let userData = userData else { return noErr }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            guard status == noErr else { return status }
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            manager.handler?(Int(hotKeyID.id))
            return noErr
        }, 1, &eventType, selfPtr, &eventHandlerRef)

        let n = min(count, HotKeyManager.keyCodes.count)
        for i in 0..<n {
            let hotKeyID = EventHotKeyID(signature: HotKeyManager.signature, id: UInt32(i + 1))
            var ref: EventHotKeyRef?
            let status = RegisterEventHotKey(
                UInt32(HotKeyManager.keyCodes[i]),
                modifiers,
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &ref
            )
            if status == noErr, let ref = ref {
                hotKeyRefs.append(ref)
            } else {
                failedKeyIndices.append(i + 1)
                Self.logger.error("Failed to register hotkey Option+\(i + 1, privacy: .public): OSStatus \(status, privacy: .public)")
            }
        }
    }

    deinit {
        hotKeyRefs.forEach { UnregisterEventHotKey($0) }
        if let eventHandlerRef = eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
        }
    }
}
