import Foundation

enum AppLanguage {
    case english
    case simplifiedChinese

    static var current: AppLanguage {
        guard let identifier = Locale.preferredLanguages.first?.lowercased() else {
            return .english
        }

        if identifier.hasPrefix("zh") {
            return .simplifiedChinese
        }

        if identifier.hasPrefix("en") {
            return .english
        }

        return .english
    }
}

enum L10n {
    static func text(_ english: String, _ simplifiedChinese: String) -> String {
        AppLanguage.current == .simplifiedChinese ? simplifiedChinese : english
    }

    static var statusItemToolTip: String {
        text("Toggle built-in display mirroring", "切换内建屏幕镜像")
    }

    static var quitMirrorOn: String {
        text("Quit MirrorOn", "退出 MirrorOn")
    }

    static var disableMirroring: String {
        text("Disable Mirroring", "关闭镜像")
    }

    static var enableMirroring: String {
        text("Enable Mirroring", "开启镜像")
    }

    static func shortcutMenuItem(_ shortcut: String) -> String {
        text("Shortcut… (\(shortcut))", "快捷键…（\(shortcut)）")
    }

    static var shortcutWindowTitle: String {
        text("MirrorOn Shortcut", "MirrorOn 快捷键")
    }

    static var globalShortcut: String {
        text("Global Shortcut", "全局快捷键")
    }

    static var shortcutHelp: String {
        text(
            "Click the field and press a key combination with at least one modifier.",
            "点击输入框后，按下包含至少一个修饰键的组合键。"
        )
    }

    static func currentShortcut(_ shortcut: String) -> String {
        text("Current: \(shortcut)", "当前：\(shortcut)")
    }

    static var resetDefault: String {
        text("Reset Default", "重置为默认")
    }

    static func defaultShortcut(_ shortcut: String) -> String {
        text("Default shortcut: \(shortcut)", "默认快捷键：\(shortcut)")
    }

    static var detectingDisplays: String {
        text("Detecting displays...", "正在检测显示器...")
    }

    static var noBuiltInDisplayDetectedAction: String {
        text("No built-in display was detected.", "未检测到内建显示器。")
    }

    static var noExternalDisplayConnectedAction: String {
        text("No external display is connected.", "未连接外接显示器。")
    }

    static func failedToChangeMirroring(_ errorCode: Int32) -> String {
        text(
            "Failed to change mirroring (\(errorCode)).",
            "切换镜像失败（\(errorCode)）。"
        )
    }

    static var noBuiltInDisplayDetectedStatus: String {
        text("No built-in display detected.", "未检测到内建显示器。")
    }

    static var connectExternalDisplay: String {
        text("Connect an external display to use mirroring.", "请连接外接显示器后使用镜像。")
    }

    static var externalDisplayMirrorsBuiltIn: String {
        text("External display mirrors the built-in display.", "外接显示器正在镜像内建显示器。")
    }

    static var externalDisplayExtended: String {
        text("External display is extended.", "外接显示器当前处于扩展模式。")
    }

    static var clickToRecord: String {
        text("Click to record", "点击录制")
    }

    static var typeShortcut: String {
        text("Type shortcut", "请输入快捷键")
    }

    static var spaceKey: String {
        text("Space", "空格")
    }

    static var returnKey: String {
        text("Return", "回车")
    }

    static var escapeKey: String {
        text("Esc", "Esc")
    }

    static func unnamedKey(_ keyCode: UInt32) -> String {
        text("Key \(keyCode)", "按键 \(keyCode)")
    }
}
