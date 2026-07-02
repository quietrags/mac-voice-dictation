import SwiftUI
import KeyboardShortcuts

struct SettingsView: View {
    @State private var isAccessibilityTrusted = Delivery.isAccessibilityTrusted

    var body: some View {
        Form {
            KeyboardShortcuts.Recorder("Push-to-talk:", name: .pushToTalk) { shortcut in
                // The app is useless with no push-to-talk key bound, so treat clearing it
                // (e.g. pressing Delete/Backspace while the recorder is focused) as "reset to
                // default" rather than leaving it unbound.
                if shortcut == nil {
                    KeyboardShortcuts.setShortcut(.defaultPushToTalk, for: .pushToTalk)
                }
            }

            Section {
                HStack {
                    Image(systemName: isAccessibilityTrusted ? "checkmark.circle.fill" : "exclamationmark.circle")
                        .foregroundStyle(isAccessibilityTrusted ? .green : .orange)
                    Text(isAccessibilityTrusted
                         ? "Typed insertion enabled"
                         : "Accessibility permission not granted — text is copied to the clipboard only")
                }
                if !isAccessibilityTrusted {
                    Button("Grant Accessibility Access…") {
                        Delivery.requestAccessibilityPermission()
                    }
                }
            } header: {
                Text("Delivery")
            } footer: {
                Text("Transcribed text is always copied to the clipboard. Grant Accessibility access to also have it typed into the focused app.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(width: 420)
        .onAppear {
            isAccessibilityTrusted = Delivery.isAccessibilityTrusted
            // Accessory apps (LSUIElement) don't activate themselves when a window opens, so
            // without this the Settings window appears behind whatever app was frontmost.
            NSApp.activate(ignoringOtherApps: true)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                isAccessibilityTrusted = Delivery.isAccessibilityTrusted
            }
        }
    }
}
