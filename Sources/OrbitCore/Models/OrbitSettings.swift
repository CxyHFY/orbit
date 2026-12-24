import Foundation

public enum AppLanguage: String, Codable, Sendable, CaseIterable, Identifiable {
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case en = "en"
    case ja = "ja"
    case ko = "ko"

    public var id: String { rawValue }

    public var nativeName: String {
        switch self {
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .en: return "English"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }

    public var localeIdentifier: String {
        switch self {
        case .zhHans: return "zh_CN"
        case .zhHant: return "zh_TW"
        case .en: return "en_US"
        case .ja: return "ja_JP"
        case .ko: return "ko_KR"
        }
    }

    public static func fromCLI(_ raw: String) -> AppLanguage? {
        switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "zh", "zh-cn", "zh_cn", "zh-hans", "zh_hans", "cn", "sc":
            return .zhHans
        case "zh-tw", "zh_tw", "zh-hk", "zh_hk", "zh-hant", "zh_hant", "tw", "tc":
            return .zhHant
        case "en", "en-us", "en_us", "en-gb", "en_gb", "english":
            return .en
        case "ja", "ja-jp", "ja_jp", "jp", "japanese":
            return .ja
        case "ko", "ko-kr", "ko_kr", "kr", "korean":
            return .ko
        default:
            return nil
        }
    }
}

public enum HotkeyPreset: String, Codable, Sendable, CaseIterable, Identifiable {
    case optionSpace
    case commandShiftSpace
    case controlSpace
    case optionN

    public var id: String { rawValue }

    // Carbon HIToolbox virtual key codes (verified against Events.h)
    public var keyCode: UInt32 {
        switch self {
        case .optionSpace, .commandShiftSpace, .controlSpace:
            return 49 // kVK_Space
        case .optionN:
            return 45 // kVK_ANSI_N
        }
    }

    // Carbon HIToolbox modifier masks (cmdKey=0x0100, shiftKey=0x0200, optionKey=0x0800, controlKey=0x1000)
    public var modifiers: UInt32 {
        switch self {
        case .optionSpace, .optionN:
            return 0x0800 // optionKey
        case .commandShiftSpace:
            return 0x0100 | 0x0200 // cmdKey | shiftKey
        case .controlSpace:
            return 0x1000 // controlKey
        }
    }

    public var displayLabel: String {
        switch self {
        case .optionSpace: return "⌥ Space"
        case .commandShiftSpace: return "⌘⇧ Space"
        case .controlSpace: return "⌃ Space"
        case .optionN: return "⌥ N"
        }
    }
}

public enum AppearanceMode: String, Codable, Sendable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .system: return s.appearanceSystem
        case .light: return s.appearanceLight
        case .dark: return s.appearanceDark
        }
    }
}

public enum MenuBarDisplayMode: String, Codable, Sendable, CaseIterable, Identifiable {
    case focusTicker
    case countOnly
    case iconOnly

    public var id: String { rawValue }

    public var displayName: String {
        localizedName(in: .zhHans)
    }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .focusTicker: return s.menuBarModeTicker
        case .countOnly: return s.menuBarModeCount
        case .iconOnly: return s.menuBarModeIcon
        }
    }
}

public enum NotchMode: String, Codable, Sendable, CaseIterable, Identifiable {
    case auto
    case builtInOnly
    case off

    public var id: String { rawValue }

    public func localizedName(in lang: AppLanguage) -> String {
        let s = OrbitStrings(lang)
        switch self {
        case .auto: return s.notchModeAuto
        case .builtInOnly: return s.notchModeBuiltIn
        case .off: return s.notchModeOff
        }
    }
}

public struct OrbitSettings: Codable, Equatable, Sendable {
    public var language: AppLanguage
    public var hotkey: HotkeyPreset
    public var appearance: AppearanceMode
    public var menuBarMode: MenuBarDisplayMode
    public var pomodoroMinutes: Int
    public var autoCaptureContext: Bool
    public var dismissOnClickOutside: Bool
    public var glassStyleRegular: Bool
    public var notchMode: NotchMode
    public var notchHoverToExpand: Bool

    public init(
        language: AppLanguage = .zhHans,
        hotkey: HotkeyPreset = .optionSpace,
        appearance: AppearanceMode = .system,
        menuBarMode: MenuBarDisplayMode = .focusTicker,
        pomodoroMinutes: Int = 25,
        autoCaptureContext: Bool = true,
        dismissOnClickOutside: Bool = true,
        glassStyleRegular: Bool = true,
        notchMode: NotchMode = .auto,
        notchHoverToExpand: Bool = true
    ) {
        self.language = language
        self.hotkey = hotkey
        self.appearance = appearance
        self.menuBarMode = menuBarMode
        self.pomodoroMinutes = max(5, min(180, pomodoroMinutes))
        self.autoCaptureContext = autoCaptureContext
        self.dismissOnClickOutside = dismissOnClickOutside
        self.glassStyleRegular = glassStyleRegular
        self.notchMode = notchMode
        self.notchHoverToExpand = notchHoverToExpand
    }

    private enum CodingKeys: String, CodingKey {
        case language
        case hotkey
        case appearance
        case menuBarMode
        case pomodoroMinutes
        case autoCaptureContext
        case dismissOnClickOutside
        case glassStyleRegular
        case notchMode
        case notchHoverToExpand
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.language = try container.decodeIfPresent(AppLanguage.self, forKey: .language) ?? .zhHans
        self.hotkey = try container.decodeIfPresent(HotkeyPreset.self, forKey: .hotkey) ?? .optionSpace
        self.appearance = try container.decodeIfPresent(AppearanceMode.self, forKey: .appearance) ?? .system
        self.menuBarMode = try container.decodeIfPresent(MenuBarDisplayMode.self, forKey: .menuBarMode) ?? .focusTicker
        let minutes = try container.decodeIfPresent(Int.self, forKey: .pomodoroMinutes) ?? 25
        self.pomodoroMinutes = max(5, min(180, minutes))
        self.autoCaptureContext = try container.decodeIfPresent(Bool.self, forKey: .autoCaptureContext) ?? true
        self.dismissOnClickOutside = try container.decodeIfPresent(Bool.self, forKey: .dismissOnClickOutside) ?? true
        self.glassStyleRegular = try container.decodeIfPresent(Bool.self, forKey: .glassStyleRegular) ?? true
        self.notchMode = try container.decodeIfPresent(NotchMode.self, forKey: .notchMode) ?? .auto
        self.notchHoverToExpand = try container.decodeIfPresent(Bool.self, forKey: .notchHoverToExpand) ?? true
    }
}
