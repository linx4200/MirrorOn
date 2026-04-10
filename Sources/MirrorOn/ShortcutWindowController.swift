import AppKit
import SwiftUI

@MainActor
final class ShortcutWindowController: NSWindowController {
    init(shortcutManager: ShortcutManager) {
        let contentView = ShortcutSettingsView(shortcutManager: shortcutManager)
        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = "MirrorOn Shortcut"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 360, height: 180))
        window.center()
        window.isReleasedWhenClosed = false

        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private struct ShortcutSettingsView: View {
    @ObservedObject var shortcutManager: ShortcutManager

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Global Shortcut")
                .font(.headline)

            Text("Click the field and press a key combination with at least one modifier.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ShortcutRecorderView(
                shortcut: Binding(
                    get: { shortcutManager.shortcut },
                    set: { shortcutManager.updateShortcut($0) }
                ),
                onShortcutChange: shortcutManager.updateShortcut
            )
            .frame(height: 30)

            HStack {
                Text("Current: \(shortcutManager.shortcut.displayString)")
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Reset Default") {
                    shortcutManager.resetToDefault()
                }
            }

            Text("Default shortcut: \(Shortcut.default.displayString)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
