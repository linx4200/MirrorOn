import ApplicationServices
import Foundation

@MainActor
final class DisplayMirrorController: ObservableObject {
    @Published private(set) var hasBuiltInDisplay = false
    @Published private(set) var hasExternalDisplay = false
    @Published private(set) var isMirroring = false
    @Published private(set) var statusText = "Detecting displays..."

    var canToggleMirroring: Bool {
        hasBuiltInDisplay && hasExternalDisplay
    }

    var onStateChange: (() -> Void)?

    init() {
        registerDisplayCallback()
        refreshState()
    }

    deinit {
        CGDisplayRemoveReconfigurationCallback(displayReconfigurationCallback, UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()))
    }

    func toggleMirroring() -> String? {
        guard let builtInDisplay = builtInDisplay else {
            refreshState()
            return "No built-in display was detected."
        }

        let externalDisplays = currentExternalDisplays(builtInDisplay: builtInDisplay)
        log(
            "toggle requested",
            details: [
                "builtIn": displayDescription(builtInDisplay),
                "externals": externalDisplays.map(displayDescription).joined(separator: ", "),
                "isMirroring": String(isMirroring)
            ]
        )
        guard !externalDisplays.isEmpty else {
            refreshState()
            return "No external display is connected."
        }

        let result = applyMirroring(
            enabled: !isMirroring,
            builtInDisplay: builtInDisplay,
            externalDisplays: externalDisplays
        )

        refreshState()

        guard result == .success else {
            return "Failed to change mirroring (\(result.rawValue))."
        }

        return nil
    }

    func refreshState() {
        let displays = onlineDisplays()
        guard let builtInDisplay = displays.first(where: isBuiltInDisplay) else {
            hasBuiltInDisplay = false
            hasExternalDisplay = false
            isMirroring = false
            statusText = "No built-in display detected."
            onStateChange?()
            return
        }

        let externalDisplays = currentExternalDisplays(builtInDisplay: builtInDisplay, displays: displays)

        hasBuiltInDisplay = true
        hasExternalDisplay = !externalDisplays.isEmpty
        isMirroring = !externalDisplays.isEmpty && externalDisplays.allSatisfy { CGDisplayMirrorsDisplay($0) == builtInDisplay }

        if externalDisplays.isEmpty {
            statusText = "Connect an external display to use mirroring."
        } else {
            statusText = isMirroring ? "External display mirrors the built-in display." : "External display is extended."
        }

        log(
            "state refreshed",
            details: [
                "online": displays.map(displayDescription).joined(separator: ", "),
                "builtIn": displayDescription(builtInDisplay),
                "externals": externalDisplays.map(displayDescription).joined(separator: ", "),
                "isMirroring": String(isMirroring),
                "status": statusText
            ]
        )

        onStateChange?()
    }

    private var builtInDisplay: CGDirectDisplayID? {
        onlineDisplays().first(where: isBuiltInDisplay)
    }

    private func onlineDisplays() -> [CGDirectDisplayID] {
        var displayCount: UInt32 = 0
        guard CGGetOnlineDisplayList(0, nil, &displayCount) == .success else {
            return []
        }

        var displays = Array(repeating: CGDirectDisplayID(), count: Int(displayCount))
        guard CGGetOnlineDisplayList(displayCount, &displays, &displayCount) == .success else {
            return []
        }

        return Array(displays.prefix(Int(displayCount)))
    }

    private func currentExternalDisplays(
        builtInDisplay: CGDirectDisplayID,
        displays: [CGDirectDisplayID]? = nil
    ) -> [CGDirectDisplayID] {
        (displays ?? onlineDisplays()).filter { $0 != builtInDisplay }
    }

    private func applyMirroring(
        enabled: Bool,
        builtInDisplay: CGDirectDisplayID,
        externalDisplays: [CGDirectDisplayID]
    ) -> CGError {
        var configuration: CGDisplayConfigRef?
        let beginResult = CGBeginDisplayConfiguration(&configuration)
        guard beginResult == .success, let configuration else {
            log(
                "failed to begin display configuration",
                details: ["error": String(beginResult.rawValue)]
            )
            return beginResult
        }

        let builtInBounds = CGDisplayBounds(builtInDisplay)
        var nextExternalOriginX = Int32(builtInBounds.maxX.rounded(.awayFromZero))
        let builtInOriginY = Int32(builtInBounds.minY.rounded(.awayFromZero))

        log(
            enabled ? "enabling mirroring" : "disabling mirroring",
            details: [
                "builtIn": displayDescription(builtInDisplay),
                "externals": externalDisplays.map(displayDescription).joined(separator: ", "),
                "targetOriginX": String(nextExternalOriginX),
                "targetOriginY": String(builtInOriginY)
            ]
        )

        for display in externalDisplays {
            let configureResult = CGConfigureDisplayMirrorOfDisplay(
                configuration,
                display,
                enabled ? builtInDisplay : kCGNullDirectDisplay
            )
            guard configureResult == .success else {
                log(
                    "failed to configure display mirroring",
                    details: [
                        "display": displayDescription(display),
                        "error": String(configureResult.rawValue)
                    ]
                )
                CGCancelDisplayConfiguration(configuration)
                return configureResult
            }

            guard !enabled else {
                continue
            }

            let originResult = CGConfigureDisplayOrigin(configuration, display, nextExternalOriginX, builtInOriginY)
            guard originResult == .success else {
                log(
                    "failed to configure display origin",
                    details: [
                        "display": displayDescription(display),
                        "error": String(originResult.rawValue)
                    ]
                )
                CGCancelDisplayConfiguration(configuration)
                return originResult
            }

            let displayWidth = max(Int32(CGDisplayBounds(display).width.rounded(.awayFromZero)), 1)
            nextExternalOriginX += displayWidth
        }

        let completeResult = CGCompleteDisplayConfiguration(configuration, .permanently)
        log(
            "completed display configuration",
            details: ["error": String(completeResult.rawValue)]
        )
        return completeResult
    }

    private func registerDisplayCallback() {
        CGDisplayRegisterReconfigurationCallback(
            displayReconfigurationCallback,
            UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        )
    }

    private func isBuiltInDisplay(_ display: CGDirectDisplayID) -> Bool {
        CGDisplayIsBuiltin(display) != 0
    }

    private func displayDescription(_ display: CGDirectDisplayID) -> String {
        let bounds = CGDisplayBounds(display)
        let mirrorTarget = CGDisplayMirrorsDisplay(display)
        return [
            "id=\(display)",
            "builtin=\(CGDisplayIsBuiltin(display) != 0)",
            "inMirrorSet=\(CGDisplayIsInMirrorSet(display) != 0)",
            "mirrors=\(mirrorTarget == kCGNullDirectDisplay ? "none" : String(mirrorTarget))",
            "bounds=\(Int(bounds.origin.x)),\(Int(bounds.origin.y)) \(Int(bounds.width))x\(Int(bounds.height))"
        ].joined(separator: " ")
    }

    private func log(_ message: String, details: [String: String] = [:]) {
        #if DEBUG
        if details.isEmpty {
            print("[MirrorOn] \(message)")
        } else {
            let payload = details
                .sorted { $0.key < $1.key }
                .map { "\($0.key)=\($0.value)" }
                .joined(separator: " | ")
            print("[MirrorOn] \(message) | \(payload)")
        }
        #endif
    }
}

private let displayReconfigurationCallback: CGDisplayReconfigurationCallBack = { _, _, userInfo in
    guard let userInfo else {
        return
    }

    let controller = Unmanaged<DisplayMirrorController>.fromOpaque(userInfo).takeUnretainedValue()
    Task { @MainActor in
        controller.refreshState()
    }
}
