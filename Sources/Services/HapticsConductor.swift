import CoreHaptics

final class HapticsConductor {
    private var engine: CHHapticEngine?
    private let supportsHaptics: Bool

    init() {
        supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        guard supportsHaptics else { return }
        do {
            let engine = try CHHapticEngine()
            engine.resetHandler = { [weak engine] in
                try? engine?.start()
            }
            engine.stoppedHandler = { _ in }
            try engine.start()
            self.engine = engine
        } catch {
            print("BlindBoxGames — failed to start haptic engine: \(error)")
        }
    }

    // A single strong, sharp tap in the rapid-fire train Bubbles plays while
    // a finger is actually within pop range — deliberately binary (full
    // strength or nothing) rather than fading in with distance, so a felt
    // tap always means "you can pop here right now," never a false lead.
    func playProximityTick() {
        playTransient(intensity: 1.0, sharpness: 0.8)
    }

    func playPop() {
        // A single instantaneous transient read as too weak to feel
        // reliably — a short sustained pulse at max intensity is a much
        // more noticeable, unmistakable buzz.
        playContinuous(intensity: 1.0, sharpness: 0.7, duration: 0.18)
    }

    func playTimeWarning() {
        playContinuous(intensity: 1.0, sharpness: 1.0, duration: 0.12)
    }

    // A short escalating triple-tap, distinct from every other haptic in
    // the app — reserved for "you just beat your own best score," so it's
    // unmistakable whenever it happens.
    func playNewRecord() {
        playTransient(intensity: 0.6, sharpness: 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.playTransient(intensity: 0.8, sharpness: 0.6)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.playTransient(intensity: 1.0, sharpness: 0.8)
        }
    }

    func playTransient(intensity: Float, sharpness: Float) {
        guard supportsHaptics, let engine else { return }
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: scaledIntensity(intensity)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: 0
        )
        play(event)
    }

    func playContinuous(intensity: Float, sharpness: Float, duration: Double) {
        guard supportsHaptics, let engine else { return }
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: scaledIntensity(intensity)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: 0,
            duration: duration
        )
        play(event)
    }

    // The Settings tab's Haptic Intensity slider — read fresh on every
    // play rather than cached, so a change takes effect immediately.
    private func scaledIntensity(_ intensity: Float) -> Float {
        intensity * Float(SettingsValues.hapticIntensity)
    }

    private func play(_ event: CHHapticEvent) {
        guard supportsHaptics, let engine else { return }
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            print("BlindBoxGames — failed to play haptic: \(error)")
        }
    }
}
