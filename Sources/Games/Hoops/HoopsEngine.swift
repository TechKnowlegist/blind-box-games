import Foundation
import Combine

@MainActor
final class HoopsEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    static let initialPeriod: Double = 1.4
    static let minPeriod: Double = 0.7
    static let periodShrinkPerMake: Double = 0.05
    static let makeToleranceFraction: Double = 0.12

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var streak: Int = 0
    @Published private(set) var meterLevel: Double = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()

    private var period: Double = HoopsEngine.initialPeriod
    private var roundStartedAt = Date()
    private var displayTimer: AnyCancellable?
    private var lastHapticBucket = -1

    func presentIntro() {
        phase = .intro
        speech.speak("Hoops. Feel the pulse swing back and forth. Tap right when it's strongest to shoot. Miss the peak and it's over.")
    }

    func startRound() {
        streak = 0
        period = Self.initialPeriod
        phase = .playing
        beginSwing()
    }

    private func beginSwing() {
        roundStartedAt = Date()
        lastHapticBucket = -1
        displayTimer?.cancel()
        displayTimer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.updateMeter() }
    }

    private func phaseProgress() -> Double {
        let elapsed = Date().timeIntervalSince(roundStartedAt)
        return elapsed.truncatingRemainder(dividingBy: period) / period
    }

    private func updateMeter() {
        guard phase == .playing else { return }
        let progress = phaseProgress()
        let intensity = (sin(progress * 2 * .pi - .pi / 2) + 1) / 2
        meterLevel = intensity

        let bucket = Int(progress * 24)
        if bucket != lastHapticBucket {
            lastHapticBucket = bucket
            haptics.playTransient(intensity: Float(0.15 + intensity * 0.6), sharpness: Float(0.2 + intensity * 0.5))
        }
    }

    func shoot() {
        guard phase == .playing else { return }
        let progress = phaseProgress()
        let distanceFromPeak = abs(progress - 0.5)
        if distanceFromPeak <= Self.makeToleranceFraction {
            streak += 1
            sounds.playSuccess()
            haptics.playTransient(intensity: 1.0, sharpness: 0.9)
            period = max(Self.minPeriod, period - Self.periodShrinkPerMake)
            beginSwing()
        } else {
            endRound()
        }
    }

    private func endRound() {
        displayTimer?.cancel()
        phase = .finished
        sounds.playFailure()
        let isNewBest = HighScoreStore.shared.submit(Double(streak), for: .hoops)
        finalAnnouncement = "Missed. You made \(streak) in a row." + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }
}
