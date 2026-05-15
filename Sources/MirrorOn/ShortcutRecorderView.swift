import AppKit
import Carbon.HIToolbox
import SwiftUI

struct ShortcutRecorderView: NSViewRepresentable {
    @Binding var shortcut: Shortcut
    let onShortcutChange: (Shortcut) -> Void

    func makeNSView(context: Context) -> ShortcutRecorderField {
        let field = ShortcutRecorderField()
        field.onShortcutChange = { newShortcut in
            onShortcutChange(newShortcut)
        }
        field.currentDisplayString = shortcut.displayString
        return field
    }

    func updateNSView(_ nsView: ShortcutRecorderField, context: Context) {
        nsView.currentDisplayString = shortcut.displayString
    }
}

final class ShortcutRecorderField: NSTextField {
    var onShortcutChange: ((Shortcut) -> Void)?
    var currentDisplayString = "" {
        didSet {
            if !isRecording {
                stringValue = currentDisplayString
            }
        }
    }

    private var isRecording = false {
        didSet {
            updatePresentation()
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        isEditable = false
        isBordered = true
        isBezeled = true
        alignment = .center
        focusRingType = .default
        font = .monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        stringValue = currentDisplayString
        updatePresentation()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var acceptsFirstResponder: Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        isRecording = true
    }

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        isRecording = false
        return resigned
    }

    override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }

        if event.keyCode == UInt16(kVK_Escape) {
            window?.makeFirstResponder(nil)
            return
        }

        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
        guard !modifiers.isEmpty else {
            NSSound.beep()
            return
        }

        let shortcut = Shortcut(
            keyCode: UInt32(event.keyCode),
            modifiers: Shortcut.carbonModifiers(from: modifiers)
        )

        onShortcutChange?(shortcut)
        window?.makeFirstResponder(nil)
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard isRecording else {
            return super.performKeyEquivalent(with: event)
        }

        keyDown(with: event)
        return true
    }

    private func updatePresentation() {
        placeholderString = L10n.clickToRecord
        stringValue = isRecording ? L10n.typeShortcut : currentDisplayString
    }
}
