import AppKit
import ApplicationServices
import HebFixCore

/// Converts selected text in place via Accessibility, with a careful clipboard/menu fallback.
@MainActor
enum SelectionConverter {
    private static let copyTitles: Set<String> = [
        "Copy", "copy", "העתק", "Копировать", "Copier", "Copiar", "Kopieren", "コピー",
    ]
    private static let pasteTitles: Set<String> = [
        "Paste", "paste", "הדבק", "Вставить", "Coller", "Pegar", "Einfügen", "ペースト",
    ]

    static func convertSelection() -> Bool {
        if let text = readSelectedTextViaAX(), !text.isEmpty {
            guard let conversion = LayoutConverter.convert(text) else { return false }
            if setSelectedTextViaAX(conversion.text) {
                return true
            }
        }

        return convertViaEditMenuClipboard()
    }

    // MARK: - AX selected text

    private static func focusedElement() -> AXUIElement? {
        let systemWide = AXUIElementCreateSystemWide()
        var focusedRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            systemWide,
            kAXFocusedUIElementAttribute as CFString,
            &focusedRaw
        ) == .success,
              let focusedRaw else {
            return nil
        }
        return (focusedRaw as! AXUIElement)
    }

    private static func readSelectedTextViaAX() -> String? {
        guard let focused = focusedElement() else { return nil }
        var textRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            focused,
            kAXSelectedTextAttribute as CFString,
            &textRaw
        ) == .success else {
            return nil
        }
        let text = textRaw as? String
        return (text?.isEmpty == true) ? nil : text
    }

    private static func setSelectedTextViaAX(_ text: String) -> Bool {
        guard let focused = focusedElement() else { return false }
        var settable: DarwinBoolean = false
        if AXUIElementIsAttributeSettable(
            focused,
            kAXSelectedTextAttribute as CFString,
            &settable
        ) == .success, !settable.boolValue {
            return false
        }
        let error = AXUIElementSetAttributeValue(
            focused,
            kAXSelectedTextAttribute as CFString,
            text as CFTypeRef
        )
        return error == .success
    }

    // MARK: - Edit menu Copy → convert → AX set / Paste

    private static func convertViaEditMenuClipboard() -> Bool {
        let pasteboard = NSPasteboard.general
        let saved = PasteboardSnapshot.capture(pasteboard)

        defer { saved.restore(to: pasteboard) }

        guard performFrontmostMenuItem(matching: .copy) else {
            return false
        }

        // Give the app a moment to update the pasteboard.
        let changeBefore = pasteboard.changeCount
        let deadline = Date().addingTimeInterval(0.5)
        var copied: String?
        while Date() < deadline {
            if pasteboard.changeCount != changeBefore,
               let text = pasteboard.string(forType: .string),
               !text.isEmpty {
                copied = text
                break
            }
            usleep(12_000)
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.01))
        }

        guard let text = copied, let conversion = LayoutConverter.convert(text) else {
            return false
        }

        if setSelectedTextViaAX(conversion.text) {
            return true
        }

        pasteboard.clearContents()
        pasteboard.setString(conversion.text, forType: .string)

        if performFrontmostMenuItem(matching: .paste) {
            usleep(40_000)
            return true
        }

        // Last resort only: synthetic ⌘V after pasteboard write.
        TextInjector.syntheticCommandV()
        usleep(40_000)
        return true
    }

    private enum MenuAction {
        case copy
        case paste
    }

    private static func performFrontmostMenuItem(matching action: MenuAction) -> Bool {
        guard let app = NSWorkspace.shared.frontmostApplication else {
            return false
        }
        let appElement = AXUIElementCreateApplication(app.processIdentifier)
        var menusRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            appElement,
            kAXMenuBarAttribute as CFString,
            &menusRaw
        ) == .success,
              let menuBar = menusRaw else {
            return false
        }
        return findAndPerform(in: menuBar as! AXUIElement, action: action)
    }

    private static func findAndPerform(in element: AXUIElement, action: MenuAction) -> Bool {
        if menuItemMatches(element, action: action) {
            let err = AXUIElementPerformAction(element, kAXPressAction as CFString)
            return err == .success
        }
        var childrenRaw: AnyObject?
        guard AXUIElementCopyAttributeValue(
            element,
            kAXChildrenAttribute as CFString,
            &childrenRaw
        ) == .success,
              let children = childrenRaw as? [AXUIElement] else {
            return false
        }
        for child in children {
            if findAndPerform(in: child, action: action) {
                return true
            }
        }
        return false
    }

    private static func menuItemMatches(_ element: AXUIElement, action: MenuAction) -> Bool {
        var cmdRaw: AnyObject?
        if AXUIElementCopyAttributeValue(
            element,
            "AXMenuItemCmdChar" as CFString,
            &cmdRaw
        ) == .success,
           let cmd = cmdRaw as? String {
            let expected = action == .copy ? "c" : "v"
            if cmd.lowercased() == expected {
                // Prefer items that look like Edit → Copy/Paste (command equivalent without weird modifiers).
                return isEnabled(element)
            }
        }

        // Action name when available (Cocoa menus often expose "copy:" / "paste:").
        var actionsRaw: CFArray?
        if AXUIElementCopyActionNames(element, &actionsRaw) == .success,
           let names = actionsRaw as? [String] {
            let needle = action == .copy ? "copy" : "paste"
            if names.contains(where: { $0.lowercased().contains(needle) }), isEnabled(element) {
                return true
            }
        }

        var titleRaw: AnyObject?
        if AXUIElementCopyAttributeValue(
            element,
            kAXTitleAttribute as CFString,
            &titleRaw
        ) == .success,
           let title = titleRaw as? String {
            let titles = action == .copy ? copyTitles : pasteTitles
            if titles.contains(title), isEnabled(element) {
                return true
            }
        }
        return false
    }

    private static func isEnabled(_ element: AXUIElement) -> Bool {
        var enabledRaw: AnyObject?
        if AXUIElementCopyAttributeValue(
            element,
            kAXEnabledAttribute as CFString,
            &enabledRaw
        ) == .success,
           let enabled = enabledRaw as? Bool {
            return enabled
        }
        return true
    }
}

/// Snapshots and restores general pasteboard items around clipboard-based conversion.
struct PasteboardSnapshot {
    private let items: [[String: Data]]

    static func capture(_ pasteboard: NSPasteboard) -> PasteboardSnapshot {
        var captured: [[String: Data]] = []
        for item in pasteboard.pasteboardItems ?? [] {
            var map: [String: Data] = [:]
            for type in item.types {
                if let data = item.data(forType: type) {
                    map[type.rawValue] = data
                }
            }
            if !map.isEmpty {
                captured.append(map)
            }
        }
        return PasteboardSnapshot(items: captured)
    }

    func restore(to pasteboard: NSPasteboard) {
        pasteboard.clearContents()
        guard !items.isEmpty else { return }
        var newItems: [NSPasteboardItem] = []
        for map in items {
            let item = NSPasteboardItem()
            for (type, data) in map {
                item.setData(data, forType: NSPasteboard.PasteboardType(type))
            }
            newItems.append(item)
        }
        pasteboard.writeObjects(newItems)
    }
}
