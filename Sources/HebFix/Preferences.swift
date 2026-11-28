import Carbon.HIToolbox
import Foundation

final class Preferences: @unchecked Sendable {
    static let shared = Preferences()

    private let defaults = UserDefaults.standard

    private enum Key {
        case excludedBundleIDs
        case isPaused
        case hotkeyKeyCode
        case hotkeyModifiers
        case hasCompletedOnboarding

        var raw: String {
            switch self {
            case .excludedBundleIDs: return "excludedBundleIDs"
            case .isPaused: return "isPaused"
            case .hotkeyKeyCode: return "convertSelectionKeyCode"
            case .hotkeyModifiers: return "convertSelectionModifiers"
            case .hasCompletedOnboarding: return "hasCompletedOnboarding"
            }
        }
    }

    /// Default apps where buffering/conversion is skipped (terminals, password managers).
    static let defaultExcludedBundleIDs: [String] = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "com.mitchellh.ghostty",
        "com.1password.1password",
        "com.1password.1password7",
        "com.1password.1password-launcher",
        "com.apple.keychainaccess",
        "com.bitwarden.desktop",
        "com.bitwarden.desktop.mas",
    ]

    /// Default ⌃⌥H (Control + Option + H). Carbon key code for H is 4.
    static let defaultHotkeyKeyCode: UInt32 = 4
    static let defaultHotkeyModifiers: UInt32 = UInt32(controlKey | optionKey)

    var excludedBundleIDs: [String] {
        get {
            if let stored = defaults.array(forKey: Key.excludedBundleIDs.raw) as? [String] {
                return stored
            }
            return Self.defaultExcludedBundleIDs
        }
        set {
            defaults.set(newValue, forKey: Key.excludedBundleIDs.raw)
        }
    }

    var isPaused: Bool {
        get { defaults.bool(forKey: Key.isPaused.raw) }
        set { defaults.set(newValue, forKey: Key.isPaused.raw) }
    }

    var hotkeyKeyCode: UInt32 {
        get {
            if defaults.object(forKey: Key.hotkeyKeyCode.raw) == nil {
                return Self.defaultHotkeyKeyCode
            }
            return UInt32(defaults.integer(forKey: Key.hotkeyKeyCode.raw))
        }
        set { defaults.set(Int(newValue), forKey: Key.hotkeyKeyCode.raw) }
    }

    var hotkeyModifiers: UInt32 {
        get {
            if defaults.object(forKey: Key.hotkeyModifiers.raw) == nil {
                return Self.defaultHotkeyModifiers
            }
            return UInt32(defaults.integer(forKey: Key.hotkeyModifiers.raw))
        }
        set { defaults.set(Int(newValue), forKey: Key.hotkeyModifiers.raw) }
    }

    var hasCompletedOnboarding: Bool {
        get { defaults.bool(forKey: Key.hasCompletedOnboarding.raw) }
        set { defaults.set(newValue, forKey: Key.hasCompletedOnboarding.raw) }
    }

    func isExcluded(bundleID: String?) -> Bool {
        guard let bundleID, !bundleID.isEmpty else { return false }
        let excluded = Set(excludedBundleIDs.map { $0.lowercased() })
        return excluded.contains(bundleID.lowercased())
    }

    func resetExclusionsToDefaults() {
        excludedBundleIDs = Self.defaultExcludedBundleIDs
    }
}
