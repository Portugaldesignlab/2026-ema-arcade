import AVFoundation
import Foundation

final class SoundEngine {
    static let shared = SoundEngine()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var isStarted = false
    var isMuted: Bool = false

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: 22050, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.25
    }

    private func ensureStarted() {
        guard !isStarted else { return }
        do {
            try engine.start()
            player.play()
            isStarted = true
        } catch {
            // Audio unavailable in headless environments; fail gracefully
        }
    }

    enum Effect {
        case jump, shoot, explosion, pickup, hit, climb, victory, powerup, cannon
    }

    func play(_ effect: Effect) {
        guard !isMuted else { return }
        ensureStarted()
        guard isStarted else { return }

        let buffer: AVAudioPCMBuffer
        switch effect {
        case .jump:
            buffer = synthSweep(f0: 240, f1: 620, duration: 0.12, square: true)
        case .shoot:
            buffer = synthSweep(f0: 880, f1: 220, duration: 0.08, square: true)
        case .cannon:
            buffer = synthNoise(duration: 0.22, lowpass: 0.25)
        case .explosion:
            buffer = synthNoise(duration: 0.28, lowpass: 0.15)
        case .pickup:
            buffer = synthArp(freqs: [523, 659, 784], step: 0.055)
        case .powerup:
            buffer = synthArp(freqs: [440, 554, 659, 880], step: 0.06)
        case .hit:
            buffer = synthSweep(f0: 190, f1: 70, duration: 0.18, square: true)
        case .climb:
            buffer = synthSweep(f0: 320, f1: 360, duration: 0.04, square: false)
        case .victory:
            buffer = synthArp(freqs: [523, 659, 784, 1046], step: 0.09)
        }
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    private func synthSweep(f0: Double, f1: Double, duration: Double, square: Bool) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let count = AVAudioFrameCount(sr * duration)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var phase = 0.0
        for i in 0..<Int(count) {
            let t = Double(i) / Double(count)
            let freq = f0 + (f1 - f0) * t
            phase += 2.0 * .pi * freq / sr
            let env = Float(1.0 - t)
            let sample: Float = square ? (sin(phase) >= 0 ? 0.5 : -0.5) : Float(sin(phase) * 0.6)
            data[i] = sample * env
        }
        return buf
    }

    private func synthArp(freqs: [Double], step: Double) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let totalDur = Double(freqs.count) * step
        let count = AVAudioFrameCount(sr * totalDur)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var phase = 0.0
        for i in 0..<Int(count) {
            let t = Double(i) / sr
            let idx = min(freqs.count - 1, Int(t / step))
            let localT = (t - Double(idx) * step) / step
            phase += 2.0 * .pi * freqs[idx] / sr
            let env = Float(max(0.0, 1.0 - localT * 0.7))
            data[i] = (sin(phase) >= 0 ? 0.45 : -0.45) * env
        }
        return buf
    }

    private func synthNoise(duration: Double, lowpass: Float) -> AVAudioPCMBuffer {
        let sr = format.sampleRate
        let count = AVAudioFrameCount(sr * duration)
        let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count)!
        buf.frameLength = count
        let data = buf.floatChannelData![0]
        var last: Float = 0
        for i in 0..<Int(count) {
            let t = Float(i) / Float(count)
            let white = Float.random(in: -1...1)
            last = last + lowpass * (white - last)
            data[i] = last * (1.0 - t) * 0.9
        }
        return buf
    }
}
