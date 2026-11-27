import AVFoundation

// Short tones synthesized in code rather than bundled audio files — no
// third-party assets needed, and it keeps the whole thing a few lines.
// One shared player node: fine for the short, mostly-non-overlapping tones
// every game uses, though two differently-panned tones scheduled back to
// back (Shell Game's shuffles) can both end up using whichever pan was set
// last if they overlap in time — a real-device tuning note, not a crash risk.
final class SoundEffects {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate: Double = 44100
    // Connecting with a nil format lets the engine infer one from the
    // mixer (typically stereo) — but every buffer below is built mono,
    // and scheduling a mono buffer against a stereo-connected node throws
    // an NSException (crashed Bubbles' pop and Ping-Pong's start). Using
    // one explicit mono format for both the connection and every buffer
    // guarantees they always match.
    private let format: AVAudioFormat

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        try? engine.start()
    }

    func playPop() {
        playTone(startFrequency: 900, endFrequency: 300, duration: 0.12)
    }

    func playTick(pan: Float = 0) {
        playTone(startFrequency: 1200, endFrequency: 1200, duration: 0.04, pan: pan, volume: 0.3)
    }

    func playSuccess() {
        playTone(startFrequency: 500, endFrequency: 1000, duration: 0.18)
    }

    func playFailure() {
        playTone(startFrequency: 300, endFrequency: 120, duration: 0.3)
    }

    func playBeep(frequency: Double = 700, duration: Double = 0.08, pan: Float = 0, volume: Float = 0.4) {
        playTone(startFrequency: frequency, endFrequency: frequency, duration: duration, pan: pan, volume: volume)
    }

    func playTone(startFrequency: Double, endFrequency: Double, duration: Double, pan: Float = 0, volume: Float = 0.4) {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }

        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let frequency = startFrequency + (endFrequency - startFrequency) * progress
            let envelope = Float(1.0 - progress)
            channel[frame] = Float(sin(2 * Double.pi * frequency * t)) * envelope * volume
        }

        if !engine.isRunning {
            try? engine.start()
        }
        // scheduleBuffer throws an uncatchable NSException if the engine
        // isn't actually running — never call it on a guess.
        guard engine.isRunning else {
            print("BlindBoxGames — audio engine not running, skipping tone")
            return
        }
        player.pan = pan
        player.scheduleBuffer(buffer, at: nil, options: [])
        if !player.isPlaying { player.play() }
    }
}
