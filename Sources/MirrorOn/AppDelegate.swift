import AppKit
import Combine

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let displayController = DisplayMirrorController()
    private let shortcutManager = ShortcutManager.shared
    private lazy var shortcutWindowController = ShortcutWindowController(shortcutManager: shortcutManager)

    private var statusItem: NSStatusItem!
    private let summaryItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggleMirrorItem = NSMenuItem(title: "", action: #selector(toggleMirroring), keyEquivalent: "")
    private let shortcutItem = NSMenuItem(title: "", action: #selector(openShortcutSettings), keyEquivalent: "")
    private let quitItem = NSMenuItem(title: "Quit MirrorOn", action: #selector(quit), keyEquivalent: "q")

    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "MirrorOn"
        statusItem.button?.toolTip = "Toggle built-in display mirroring"

        toggleMirrorItem.target = self
        shortcutItem.target = self
        quitItem.target = self

        let menu = NSMenu()
        menu.addItem(summaryItem)
        menu.addItem(.separator())
        menu.addItem(toggleMirrorItem)
        menu.addItem(shortcutItem)
        menu.addItem(.separator())
        menu.addItem(quitItem)
        statusItem.menu = menu

        displayController.onStateChange = { [weak self] in
            self?.updateMenu()
        }

        shortcutManager.onTrigger = { [weak self] in
            Task { @MainActor in
                self?.toggleMirroring(nil)
            }
        }

        shortcutManager.$shortcut
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateMenu()
            }
            .store(in: &cancellables)

        updateMenu()
    }

    @objc
    private func toggleMirroring(_ sender: Any?) {
        let error = displayController.toggleMirroring()
        if let error {
            NSSound.beep()
            summaryItem.title = error
        }
        updateMenu()
    }

    @objc
    private func openShortcutSettings() {
        NSApp.activate(ignoringOtherApps: true)
        shortcutWindowController.showWindow(nil)
        shortcutWindowController.window?.makeKeyAndOrderFront(nil)
    }

    @objc
    private func quit() {
        NSApp.terminate(nil)
    }

    private func updateMenu() {
        summaryItem.title = displayController.statusText
        summaryItem.isEnabled = false

        toggleMirrorItem.title = displayController.isMirroring ? "Disable Mirroring" : "Enable Mirroring"
        toggleMirrorItem.isEnabled = displayController.canToggleMirroring

        shortcutItem.title = "Shortcut… (\(shortcutManager.shortcut.displayString))"
        statusItem.button?.appearsDisabled = !displayController.canToggleMirroring
        statusItem.button?.toolTip = displayController.statusText
    }
}
