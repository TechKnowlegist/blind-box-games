import CoreHaptics

// Short haptic transients rather than a continuous rumble — easier to make
// reliable than real-time parameter curves, and the varying intensity/
// sharpness as the finger nears a bubble still reads clearly as "hot/cold".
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

    func playProximityTick(normalizedCloseness: Double) {
        let intensity = Float(0.2 + 0.8 * normalizedCloseness)
        let sharpness = Float(0.2 + 0.6 * normalizedCloseness)
        playTransient(intensity: intensity, sharpness: sharpness)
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
