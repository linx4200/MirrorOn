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
    private let quitItem = NSMenuItem(title: L10n.quitMirrorOn, action: #selector(quit), keyEquivalent: "q")

    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        configureStatusItemButton()
        statusItem.button?.toolTip = L10n.statusItemToolTip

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

    private func configureStatusItemButton() {
        guard let button = statusItem.button else { return }

        if let iconURL = Bundle.main.url(forResource: "StatusBarIcon", withExtension: "png"),
           let icon = NSImage(contentsOf: iconURL) {
            icon.isTemplate = true
            icon.size = NSSize(width: 18, height: 18)
            button.image = icon
            button.imagePosition = .imageOnly
            button.title = ""
            button.setAccessibilityLabel("MirrorOn")
            return
        }

        button.title = "MirrorOn"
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

        toggleMirrorItem.title = displayController.isMirroring ? L10n.disableMirroring : L10n.enableMirroring
        toggleMirrorItem.isEnabled = displayController.canToggleMirroring

        shortcutItem.title = L10n.shortcutMenuItem(shortcutManager.shortcut.displayString)
        quitItem.title = L10n.quitMirrorOn
        statusItem.button?.appearsDisabled = !displayController.canToggleMirroring
        statusItem.button?.toolTip = displayController.statusText
    }
}
