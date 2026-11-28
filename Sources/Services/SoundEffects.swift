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

    // A distinct two-note rising "ta-da" — deliberately different from
    // playSuccess() (used for ordinary in-round positive moments) so a new
    // personal best stands out as something bigger.
    func playNewRecord() {
        playTone(startFrequency: 600, endFrequency: 900, duration: 0.15, volume: 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.playTone(startFrequency: 900, endFrequency: 1400, duration: 0.22, volume: 0.55)
        }
    }

    func playBeep(frequency: Double = 700, duration: Double = 0.08, pan: Float = 0, volume: Float = 0.4) {
        playTone(startFrequency: frequency, endFrequency: frequency, duration: duration, pan: pan, volume: volume)
    }

    // Ping Pong's three distinct cues — a soft serve, a sharper "ball's in
    // range now" alert, and a percussive paddle "thwock" on a real hit —
    // so each moment is tellable apart by ear, not just three beeps.
    func playServe(pan: Float = 0) {
        playTone(startFrequency: 600, endFrequency: 600, duration: 0.05, pan: pan, volume: 0.3)
    }

    func playBallApproach(pan: Float = 0) {
        playTone(startFrequency: 400, endFrequency: 900, duration: 0.1, pan: pan, volume: 0.35)
    }

    func playPaddleHit(pan: Float = 0) {
        playPercussive(frequency: 950, duration: 0.09, pan: pan, volume: 0.55)
    }

    func playTone(startFrequency: Double, endFrequency: Double, duration: Double, pan: Float = 0, volume: Float = 0.4) {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }

        let scaledVolume = volume * Float(SettingsValues.soundVolume)
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let frequency = startFrequency + (endFrequency - startFrequency) * progress
            let envelope = Float(1.0 - progress)
            channel[frame] = Float(sin(2 * Double.pi * frequency * t)) * envelope * scaledVolume
        }
        schedule(buffer, pan: pan)
    }

    // A sharper, more percussive "knock" than playTone's soft linear
    // fade-out — an exponential decay plus a quiet overtone reads much
    // closer to a physical paddle hit than a plain sine sweep.
    private func playPercussive(frequency: Double, duration: Double, pan: Float, volume: Float) {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }

        let scaledVolume = volume * Float(SettingsValues.soundVolume)
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let envelope = Float(exp(-6.0 * progress))
            let fundamental = Float(sin(2 * Double.pi * frequency * t))
            let overtone = Float(sin(2 * Double.pi * frequency * 2 * t)) * 0.3
            channel[frame] = (fundamental + overtone) * envelope * scaledVolume
        }
        schedule(buffer, pan: pan)
    }

    private func schedule(_ buffer: AVAudioPCMBuffer, pan: Float) {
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
