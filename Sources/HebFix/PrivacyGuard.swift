import AppKit
import ApplicationServices
import Carbon

/// Skips buffering and conversion in secure fields, excluded apps, and secure event input.
enum PrivacyGuard {
    static func shouldSkip(excludedBundleIDsCheck: (String?) -> Bool) -> Bool {
        if IsSecureEventInputEnabled() { return true }
        if excludedBundleIDsCheck(frontmostBundleID()) { return true }
        if focusedElementIsSecureTextField() { return true }
        return false
    }

    static func frontmostBundleID() -> String? {
        NSWorkspace.shared.frontmostApplication?.bundleIdentifier
    }

    static func focusedElementIsSecureTextField() -> Bool {
        let systemWide = AXUIElementCreateSystemWide()
        var focusedRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            systemWide,
            kAXFocusedUIElementAttribute as CFString,
            &focusedRaw
        ) == .success,
              let focused = focusedRaw else {
            return false
        }
        let element = focused as! AXUIElement
        var roleRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            element,
            kAXRoleAttribute as CFString,
            &roleRaw
        ) == .success,
              let role = roleRaw as? String else {
            return false
        }
        // kAXSecureTextFieldRole is "AXSecureTextField"
        return role == "AXSecureTextField"
    }
}
