import Foundation
import Combine

@MainActor
final class PingPongEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    static let initialWindow: Double = 1.6
    static let windowShrinkPerHit: Double = 0.05
    static let minWindow: Double = 0.6

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var streak: Int = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()
    private let motion = MotionConductor()

    private var awaitingReturn = false
    private var volleyTimer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Ping Pong. Hold your phone like normal. When you hear and feel the ball coming, flick the phone forward to hit it back. Miss the timing and it's game over.")
    }

    func startRound() {
        streak = 0
        phase = .playing
        motion.startFlickDetection { [weak self] in
            self?.handleFlick()
        }
        scheduleNextVolley()
    }

    private func scheduleNextVolley() {
        awaitingReturn = true
        sounds.playBeep(frequency: 500, duration: 0.08)
        haptics.playTransient(intensity: 0.4, sharpness: 0.4)

        let window = max(Self.minWindow, Self.initialWindow - Double(streak) * Self.windowShrinkPerHit)
        volleyTimer?.cancel()
        volleyTimer = Just(())
            .delay(for: .seconds(window), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in self?.handleMiss() }
    }

    private func handleFlick() {
        guard phase == .playing, awaitingReturn else { return }
        awaitingReturn = false
        volleyTimer?.cancel()
        streak += 1
        haptics.playTransient(intensity: 0.9, sharpness: 0.8)
        sounds.playTick()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self, self.phase == .playing else { return }
            self.scheduleNextVolley()
        }
    }

    private func handleMiss() {
        guard phase == .playing, awaitingReturn else { return }
        awaitingReturn = false
        endRound()
    }

    private func endRound() {
        motion.stop()
        volleyTimer?.cancel()
        phase = .finished
        sounds.playFailure()
        finalAnnouncement = "Game over. You rallied \(streak) in a row."
        speech.speak(finalAnnouncement)
    }
}
