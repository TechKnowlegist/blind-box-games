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
    // The ball only actually becomes reachable after this fraction of the
    // window has elapsed — flicking before that is a genuine swing-and-miss,
    // not a no-op, so just flicking constantly as fast as possible can't
    // reliably win: most of those flicks land before the ball is there.
    static let hittableFraction: Double = 0.55

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var streak: Int = 0
    @Published private(set) var finalAnnouncement: String = ""
    @Published private(set) var approachProgress: Double = 0
    @Published private(set) var isHittable: Bool = false
    @Published private(set) var hitPulse: Int = 0

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()
    private let motion = MotionConductor()

    private var awaitingReturn = false
    private var volleyStartedAt = Date()
    private var currentWindow: Double = PingPongEngine.initialWindow
    private var volleyTimer: AnyCancellable?
    private var displayTimer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Ping Pong. Hold your phone like normal. Wait for the ball to actually get close, then flick the phone forward to hit it back. Flick too early and you'll swing and miss. Miss the timing either way and it's game over.")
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
        isHittable = false
        approachProgress = 0
        volleyStartedAt = Date()
        sounds.playServe()
        haptics.playTransient(intensity: 0.3, sharpness: 0.3)

        let window = max(Self.minWindow, Self.initialWindow - Double(streak) * Self.windowShrinkPerHit)
        currentWindow = window

        volleyTimer?.cancel()
        volleyTimer = Just(())
            .delay(for: .seconds(window), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in self?.handleMiss() }

        displayTimer?.cancel()
        displayTimer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.updateApproach() }
    }

    private func updateApproach() {
        guard phase == .playing, awaitingReturn else { return }
        let hittableAt = currentWindow * Self.hittableFraction
        let elapsed = Date().timeIntervalSince(volleyStartedAt)

        if !isHittable, elapsed >= hittableAt {
            isHittable = true
            sounds.playBallApproach()
            haptics.playTransient(intensity: 0.7, sharpness: 0.6)
        }

        approachProgress = min(1.0, elapsed / max(hittableAt, 0.01))
    }

    private func handleFlick() {
        guard phase == .playing, awaitingReturn else { return }

        guard isHittable else {
            // Swung before the ball was actually in range.
            endRound()
            return
        }

        awaitingReturn = false
        volleyTimer?.cancel()
        displayTimer?.cancel()
        streak += 1
        hitPulse += 1
        haptics.playContinuous(intensity: 1.0, sharpness: 0.8, duration: 0.1)
        sounds.playPaddleHit()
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
        displayTimer?.cancel()
        awaitingReturn = false
        phase = .finished
        sounds.playFailure()
        let isNewBest = HighScoreStore.shared.submit(Double(streak), for: .pingPong)
        finalAnnouncement = "Game over. You rallied \(streak) in a row." + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }
}
