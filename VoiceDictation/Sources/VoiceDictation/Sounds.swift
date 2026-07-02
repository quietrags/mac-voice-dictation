import AppKit

/// Audible feedback so recording/transcribing state is obvious without looking at the menu bar.
enum Sounds {
    static func recordingStarted() {
        NSSound(named: "Tink")?.play()
    }

    static func transcriptionDelivered() {
        NSSound(named: "Pop")?.play()
    }

    static func error() {
        NSSound(named: "Basso")?.play()
    }
}
