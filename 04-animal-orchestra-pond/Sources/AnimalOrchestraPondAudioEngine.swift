import AVFoundation
import Foundation

/// Safe, zero-latency polyphonic audio engine tuned for toddlers (iPadOS + macOS).
/// Applies soft-knee limiting and gentle harmonic decay so multi-finger taps never distort.
public final class AnimalOrchestraPondAudioEngine: ObservableObject {
    private let engine = AVAudioEngine()
    private let mixer = AVAudioMixerNode()
    private let limiter = AVAudioUnitDynamicsProcessor()
    private let speech = AVSpeechSynthesizer()

    public init() {
        configureAudioSession()
        engine.attach(mixer)
        engine.attach(limiter)
        engine.connect(mixer, to: limiter, format: nil)
        engine.connect(limiter, to: engine.mainMixerNode, format: nil)
        limiter.threshold = -6.0
        limiter.headRoom = 3.0
        try? engine.start()
    }

    private func configureAudioSession() {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif
    }

    public func playNote(frequency: Double, spokenLabel: String? = nil) {
        let sampleRate = 44100.0
        let duration = 0.85
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }

        buffer.frameLength = frameCount
        let samples = buffer.floatChannelData![0]
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let env = exp(-t * 4.2) * min(1.0, t / 0.008)
            let fundamental = sin(2.0 * .pi * frequency * t)
            let harmonic = 0.25 * sin(2.0 * .pi * frequency * 2.0 * t)
            samples[i] = Float((fundamental + harmonic) * env * 0.45)
        }

        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: mixer, format: format)
        player.scheduleBuffer(buffer, at: nil, options: []) { [weak self] in
            DispatchQueue.main.async {
                self?.engine.detach(player)
            }
        }
        player.play()

        if let label = spokenLabel {
            speech.stopSpeaking(at: .immediate)
            let utterance = AVSpeechUtterance(string: label)
            utterance.rate = 0.44
            utterance.pitchMultiplier = 1.12
            speech.speak(utterance)
        }
    }
}
