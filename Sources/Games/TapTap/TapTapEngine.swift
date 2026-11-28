import Foundation
import Combine

@MainActor
final class TapTapEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    static let roundDuration: Double = 5
    static let targetRange: ClosedRange<Int> = 5...20

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var target: Int = 0
    @Published private(set) var tapCount: Int = 0
    @Published private(set) var timeRemaining: Double = TapTapEngine.roundDuration
    @Published private(set) var finalAnnouncement: String = ""
    @Published private(set) var pulseID: Int = 0

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()
    private var timer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Tap Tap. I'll tell you a number. Tap that many times, exactly, before time runs out.")
    }

    func startRound() {
        target = Int.random(in: Self.targetRange)
        tapCount = 0
        timeRemaining = Self.roundDuration
        phase = .playing
        speech.speak("Tap \(target) times.")

        timer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(dt: 1.0 / 30.0) }
    }

    func registerTap() {
        guard phase == .playing else { return }
        tapCount += 1
        pulseID += 1
        haptics.playTransient(intensity: 0.5, sharpness: 0.6)
    }

    private func tick(dt: Double) {
        guard phase == .playing else { return }
        timeRemaining = max(0, timeRemaining - dt)
        if timeRemaining <= 0 {
            endRound()
        }
    }

    private func endRound() {
        timer?.cancel()
        timer = nil
        phase = .finished
        let isNewBest = HighScoreStore.shared.submit(Double(abs(target - tapCount)), for: .tapTap)
        if tapCount == target {
            sounds.playSuccess()
            finalAnnouncement = "Exactly \(target). You got it." + (isNewBest ? " New best!" : "")
        } else {
            sounds.playFailure()
            finalAnnouncement = "You needed \(target), you tapped \(tapCount). Game over." + (isNewBest ? " New best!" : "")
        }
        speech.speak(finalAnnouncement)
    }
}
