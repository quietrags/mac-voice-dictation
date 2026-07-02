import SwiftUI

@main
struct VoiceDictationApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        MenuBarExtra("Voice Dictation", systemImage: symbolName(for: appState.status)) {
            MenuBarContentView(appState: appState)
        }
        Settings {
            SettingsView()
        }
    }

    private func symbolName(for status: AppState.Status) -> String {
        switch status {
        case .idle: return "mic"
        case .recording: return "mic.fill"
        case .transcribing: return "ellipsis.circle"
        case .error: return "exclamationmark.triangle"
        }
    }
}

private struct MenuBarContentView: View {
    var appState: AppState

    var body: some View {
        Text(statusText)
        Divider()
        SettingsLink {
            Text("Settings…")
        }
        Button("Quit Voice Dictation") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }

    private var statusText: String {
        switch appState.status {
        case .idle: return "Idle — hold hotkey to dictate"
        case .recording: return "Recording…"
        case .transcribing: return "Transcribing…"
        case .error(let message): return "Error: \(message)"
        }
    }
}
