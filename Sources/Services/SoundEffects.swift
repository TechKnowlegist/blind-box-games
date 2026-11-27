import AVFoundation

// Short tones synthesized in code rather than bundled audio files — no
// third-party assets needed, and it keeps the whole thing a few lines.
final class SoundEffects {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate: Double = 44100

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)
        try? engine.start()
    }

    func playPop() {
        play(startFrequency: 900, endFrequency: 300, duration: 0.12)
    }

    private func play(startFrequency: Double, endFrequency: Double, duration: Double) {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return }

        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let frequency = startFrequency + (endFrequency - startFrequency) * progress
            let envelope = Float(1.0 - progress)
            channel[frame] = Float(sin(2 * Double.pi * frequency * t)) * envelope * 0.4
        }

        if !engine.isRunning { try? engine.start() }
        player.scheduleBuffer(buffer, at: nil, options: [])
        if !player.isPlaying { player.play() }
    }
}
