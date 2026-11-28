import Foundation
import Combine

@MainActor
final class CombinationLockEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    static let totalNumbers = 3
    static let tickSpacing: Double = .pi / 10       // small click roughly every 18 degrees of turn
    static let targetTolerance: Double = .pi / 18   // within ~10 degrees counts as "on it"
    static let holdDuration: Double = 3.0

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var numbersCracked: Int = 0
    @Published private(set) var holdProgress: Double = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()
    private let motion = MotionConductor()

    private var targetAngle: Double = 0
    private var lastTickBucket = Int.min
    private var holdStartedAt: Date?
    private var startedAt = Date()

    func presentIntro() {
        phase = .intro
        speech.speak("Combination Lock. Rotate your phone around. You'll feel small clicks as you turn, and a stronger click when you hit the number. Hold still on it for three seconds. Do that three times — as fast as you can.")
    }

    func startRound() {
        numbersCracked = 0
        startedAt = Date()
        phase = .playing
        beginNextNumber()
    }

    private func beginNextNumber() {
        lastTickBucket = Int.min
        holdProgress = 0
        holdStartedAt = nil
        targetAngle = Double.random(in: -.pi...(.pi))
        motion.startRelativeRotation { [weak self] delta in
            self?.handleRotation(delta)
        }
    }

    private func handleRotation(_ delta: Double) {
        guard phase == .playing else { return }

        let distanceToTarget = abs(angleDifference(delta, targetAngle))
        let bucket = Int((delta / Self.tickSpacing).rounded())
        if bucket != lastTickBucket {
            lastTickBucket = bucket
            if distanceToTarget > Self.targetTolerance {
                haptics.playTransient(intensity: 0.3, sharpness: 0.3)
            }
        }

        if distanceToTarget <= Self.targetTolerance {
            if holdStartedAt == nil {
                holdStartedAt = Date()
                haptics.playTransient(intensity: 1.0, sharpness: 0.9)
            }
            let held = Date().timeIntervalSince(holdStartedAt ?? Date())
            holdProgress = min(1.0, held / Self.holdDuration)
            if held >= Self.holdDuration {
                crackNumber()
            }
        } else {
            holdStartedAt = nil
            holdProgress = 0
        }
    }

    private func angleDifference(_ a: Double, _ b: Double) -> Double {
        var diff = a - b
        while diff > .pi { diff -= 2 * .pi }
        while diff < -.pi { diff += 2 * .pi }
        return diff
    }

    private func crackNumber() {
        motion.stop()
        numbersCracked += 1
        sounds.playSuccess()
        if numbersCracked >= Self.totalNumbers {
            endRound()
        } else {
            speech.speak("Number \(numbersCracked) of \(Self.totalNumbers).")
            beginNextNumber()
        }
    }

    private func endRound() {
        phase = .finished
        let elapsed = Date().timeIntervalSince(startedAt)
        let isNewBest = HighScoreStore.shared.submit(elapsed, for: .combinationLock)
        finalAnnouncement = String(format: "Safe open. %.1f seconds.", elapsed) + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }
}
