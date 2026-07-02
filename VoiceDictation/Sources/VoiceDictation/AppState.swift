import AVFAudio
import Observation

@MainActor
@Observable
final class AppState {
    enum Status: Equatable {
        case idle
        case recording
        case transcribing
        case error(String)
    }

    private(set) var status: Status = .idle

    private let audioCapture = AudioCapture()
    private let transcriber = Transcriber()
    private var hotkeyManager: HotkeyManager?

    init() {
        Task { await transcriber.preload() }
        hotkeyManager = HotkeyManager(
            onKeyDown: { [weak self] in self?.startRecording() },
            onKeyUp: { [weak self] in self?.stopRecordingAndTranscribe() }
        )
    }

    private func startRecording() {
        guard status != .recording else { return }

        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            beginCapture()
        case .undetermined:
            AVAudioApplication.requestRecordPermission { [weak self] granted in
                Task { @MainActor in
                    if granted {
                        self?.beginCapture()
                    } else {
                        self?.status = .error("Microphone access denied.")
                    }
                }
            }
        case .denied:
            status = .error("Microphone access denied. Enable it in System Settings > Privacy & Security > Microphone.")
        @unknown default:
            status = .error("Unknown microphone permission state.")
        }
    }

    private func beginCapture() {
        do {
            try audioCapture.start()
            status = .recording
            Sounds.recordingStarted()
        } catch {
            status = .error("Couldn't start recording: \(error.localizedDescription)")
            Sounds.error()
        }
    }

    private func stopRecordingAndTranscribe() {
        guard status == .recording else { return }
        let samples = audioCapture.stop()
        status = .transcribing

        Task {
            do {
                let raw = try await transcriber.transcribe(samples)
                let cleaned = Cleanup.strip(raw)
                Delivery.deliver(cleaned)
                status = .idle
                Sounds.transcriptionDelivered()
            } catch {
                status = .error("Transcription failed: \(error.localizedDescription)")
                Sounds.error()
            }
        }
    }
}
