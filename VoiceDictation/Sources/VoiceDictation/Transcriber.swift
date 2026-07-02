import WhisperKit

/// Step 3 — on-device speech-to-text via WhisperKit, large-v3-turbo.
/// The model is loaded once and reused; loading happens off the hotkey path (see `preload()`).
actor Transcriber {
    static let modelName = "large-v3-v20240930_turbo"

    private var pipeline: WhisperKit?
    private var loadTask: Task<WhisperKit, Error>?

    /// Kicks off model loading in the background so it's ready before the first hotkey release.
    func preload() {
        guard loadTask == nil else { return }
        loadTask = Task {
            try await WhisperKit(WhisperKitConfig(model: Self.modelName))
        }
    }

    private func pipe() async throws -> WhisperKit {
        if let pipeline { return pipeline }
        preload()
        let pipe = try await loadTask!.value
        pipeline = pipe
        return pipe
    }

    /// Transcribes a buffered 16kHz mono clip in one batch pass.
    func transcribe(_ samples: [Float]) async throws -> String {
        let pipe = try await pipe()
        let results = try await pipe.transcribe(audioArray: samples)
        return results.map { $0.text }.joined(separator: " ")
    }
}
