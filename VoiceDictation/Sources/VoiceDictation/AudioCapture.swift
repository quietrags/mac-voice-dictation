import AVFoundation

/// Step 2 — records mic input while the hotkey is held, converting inline to 16kHz mono.
/// Per spec: conversion happens inside the tap callback via AVAudioConverter; no AVAudioMixerNode
/// (introduces audible artifacts), and the input node only delivers audio at the hardware's native rate.
final class AudioCapture {
    private let engine = AVAudioEngine()
    private let outputFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 16_000, channels: 1, interleaved: false)!

    private var converter: AVAudioConverter?
    private var samples: [Float] = []
    private let lock = NSLock()

    func start() throws {
        lock.withLock { samples.removeAll() }

        let inputNode = engine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        guard let converter = AVAudioConverter(from: inputFormat, to: outputFormat) else {
            throw AudioCaptureError.converterUnavailable
        }
        self.converter = converter

        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { [weak self] buffer, _ in
            self?.convertAndAppend(buffer, converter: converter)
        }

        engine.prepare()
        try engine.start()
    }

    /// Stops the tap and returns the buffered 16kHz mono clip.
    func stop() -> [Float] {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        converter = nil
        return lock.withLock { samples }
    }

    private func convertAndAppend(_ buffer: AVAudioPCMBuffer, converter: AVAudioConverter) {
        let ratio = outputFormat.sampleRate / converter.inputFormat.sampleRate
        let outputCapacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 16
        guard let outBuffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: outputCapacity) else { return }

        var consumed = false
        var error: NSError?
        converter.convert(to: outBuffer, error: &error) { _, inputStatus in
            guard !consumed else {
                inputStatus.pointee = .noDataNow
                return nil
            }
            consumed = true
            inputStatus.pointee = .haveData
            return buffer
        }
        guard error == nil, let channelData = outBuffer.floatChannelData else { return }

        let frameLength = Int(outBuffer.frameLength)
        let newSamples = UnsafeBufferPointer(start: channelData[0], count: frameLength)
        lock.withLock { samples.append(contentsOf: newSamples) }
    }
}

enum AudioCaptureError: Error {
    case converterUnavailable
}
