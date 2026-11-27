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
        playTransient(intensity: 1.0, sharpness: 0.9)
    }

    func playTimeWarning() {
        playTransient(intensity: 0.7, sharpness: 1.0)
    }

    private func playTransient(intensity: Float, sharpness: Float) {
        guard supportsHaptics, let engine else { return }
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
            ],
            relativeTime: 0
        )
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            print("BlindBoxGames — failed to play haptic: \(error)")
        }
    }
}
