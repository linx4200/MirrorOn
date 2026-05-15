import AppKit
import Carbon.HIToolbox

struct Shortcut: Codable, Equatable {
    let keyCode: UInt32
    let modifiers: UInt32

    static let `default` = Shortcut(
        keyCode: UInt32(kVK_ANSI_M),
        modifiers: UInt32(cmdKey | controlKey)
    )

    var displayString: String {
        let parts = [
            modifiers.contains(controlKey) ? "⌃" : nil,
            modifiers.contains(optionKey) ? "⌥" : nil,
            modifiers.contains(shiftKey) ? "⇧" : nil,
            modifiers.contains(cmdKey) ? "⌘" : nil,
            KeyCodeFormatter.displayName(for: keyCode)
        ]

        return parts.compactMap { $0 }.joined()
    }

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0

        if flags.contains(.command) {
            result |= UInt32(cmdKey)
        }
        if flags.contains(.control) {
            result |= UInt32(controlKey)
        }
        if flags.contains(.option) {
            result |= UInt32(optionKey)
        }
        if flags.contains(.shift) {
            result |= UInt32(shiftKey)
        }

        return result
    }
}

final class ShortcutManager: ObservableObject, @unchecked Sendable {
    static let shared = ShortcutManager()

    @Published private(set) var shortcut: Shortcut

    var onTrigger: (() -> Void)?

    private let defaultsKey = "globalShortcut"
    private let hotKeyID = EventHotKeyID(signature: OSType(0x4D524F4E), id: 1)

    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?

    private init() {
        shortcut = Self.loadShortcut(defaultsKey: defaultsKey) ?? .default
        installEventHandler()
        registerShortcut()
    }

    deinit {
        unregisterShortcut()

        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
        }
    }

    func updateShortcut(_ shortcut: Shortcut) {
        self.shortcut = shortcut
        persist(shortcut)
        registerShortcut()
    }

    func resetToDefault() {
        updateShortcut(.default)
    }

    private func installEventHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            shortcutEventHandler,
            1,
            &eventType,
            UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()),
            &eventHandlerRef
        )
    }

    private func registerShortcut() {
        unregisterShortcut()

        RegisterEventHotKey(
            UInt32(shortcut.keyCode),
            UInt32(shortcut.modifiers),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
    }

    private func unregisterShortcut() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
    }

    private func persist(_ shortcut: Shortcut) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(shortcut) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }

    private static func loadShortcut(defaultsKey: String) -> Shortcut? {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey) else {
            return nil
        }

        return try? JSONDecoder().decode(Shortcut.self, from: data)
    }

    fileprivate func handleEvent(_ event: EventRef?) -> OSStatus {
        guard let event else {
            return OSStatus(eventNotHandledErr)
        }

        var eventHotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &eventHotKeyID
        )

        guard status == noErr else {
            return status
        }

        guard eventHotKeyID.id == hotKeyID.id, eventHotKeyID.signature == hotKeyID.signature else {
            return OSStatus(eventNotHandledErr)
        }

        onTrigger?()
        return noErr
    }
}

private let shortcutEventHandler: EventHandlerUPP = { _, event, userData in
    guard let userData else {
        return OSStatus(eventNotHandledErr)
    }

    let manager = Unmanaged<ShortcutManager>.fromOpaque(userData).takeUnretainedValue()
    return manager.handleEvent(event)
}

private enum KeyCodeFormatter {
    static func displayName(for keyCode: UInt32) -> String {
        switch Int(keyCode) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_Space: return L10n.spaceKey
        case kVK_Return: return L10n.returnKey
        case kVK_Escape: return L10n.escapeKey
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        default:
            return L10n.unnamedKey(keyCode)
        }
    }
}

private extension UInt32 {
    func contains(_ value: Int) -> Bool {
        self & UInt32(value) != 0
    }
}
