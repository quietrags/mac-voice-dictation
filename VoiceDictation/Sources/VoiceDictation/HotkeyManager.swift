import KeyboardShortcuts

extension KeyboardShortcuts.Shortcut {
    static let defaultPushToTalk = Self(.backtick, modifiers: [.option])
}

extension KeyboardShortcuts.Name {
    static let pushToTalk = Self("pushToTalk", default: .defaultPushToTalk)
}

/// Step 1 — system-wide push-to-talk hotkey, no Accessibility permission required.
@MainActor
final class HotkeyManager {
    init(onKeyDown: @escaping () -> Void, onKeyUp: @escaping () -> Void) {
        // Guards against a shortcut left cleared/unbound from a previous run (e.g. stored as
        // an invalid value some other way) — the app is useless with no key bound at all.
        if KeyboardShortcuts.getShortcut(for: .pushToTalk) == nil {
            KeyboardShortcuts.setShortcut(.defaultPushToTalk, for: .pushToTalk)
        }

        KeyboardShortcuts.onKeyDown(for: .pushToTalk, action: onKeyDown)
        KeyboardShortcuts.onKeyUp(for: .pushToTalk, action: onKeyUp)
    }
}
