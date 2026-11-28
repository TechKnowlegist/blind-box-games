import Foundation
import Combine
import CoreGraphics

@MainActor
final class BubblesEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    struct PopEffect: Identifiable {
        let id = UUID()
        let position: CGPoint
        let createdAt: Date
    }

    static let startingTime: Double = 30
    static let bonusPerPop: Double = 1
    static let warningThreshold: Int = 5
    static let targetBubbleCount = 4
    static let bubbleLifespanRange: ClosedRange<Double> = 4...9
    static let popRadius: CGFloat = 36
    // The haptic "you're on it" signal is a rapid, fixed-rate train of
    // strong taps fired only within popRadius — no gradient, no weaker
    // ticks at a distance. Anything less than this felt nothing at all,
    // which was the point: a tap now always means you're actually standing
    // on a poppable spot, never a misleading "warmer" hint outside it.
    static let proximityTapInterval: Double = 0.09
    // Lifting your finger just pauses the search — it marks a spot. A
    // separate, quick follow-up tap near that same spot within this window
    // is what actually confirms the pop, matching the original's two-step
    // "feel it, then tap exactly there" motion instead of popping on release.
    static let popConfirmRadius: CGFloat = 40
    static let popConfirmWindow: Double = 1.0
    static let popEffectLifetime: Double = 0.6

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var bubbles: [Bubble] = []
    @Published private(set) var timeRemaining: Double = BubblesEngine.startingTime
    @Published private(set) var score: Int = 0
    @Published private(set) var finalAnnouncement: String = ""
    @Published private(set) var popEffects: [PopEffect] = []

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()
    private var playfield: CGSize = .zero
    private var lastWarningSecond = Int.max
    private var timeSinceLastProximityTick: Double = .infinity
    private var armedPopLocation: CGPoint?
    private var armedPopExpiresAt: Date?
    private var timer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Bubbles. Drag your finger around the screen. You'll feel a burst of taps the instant you're right on a bubble. Lift your finger, then tap that same spot to pop it. Each pop adds a second to your time. You have thirty seconds. Starting now.")
    }

    func startRound(in size: CGSize) {
        playfield = size
        bubbles = (0..<Self.targetBubbleCount).map { _ in spawnBubble() }
        timeRemaining = Self.startingTime
        score = 0
        lastWarningSecond = Int.max
        timeSinceLastProximityTick = .infinity
        armedPopLocation = nil
        armedPopExpiresAt = nil
        popEffects = []
        phase = .playing

        timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(dt: 1.0 / 60.0) }
    }

    func updateFinger(at point: CGPoint) {
        guard phase == .playing, let nearest = nearestBubble(to: point) else { return }
        let distance = hypot(nearest.position.x - point.x, nearest.position.y - point.y)
        guard distance <= Self.popRadius else {
            // Reset so the train starts immediately the next time the
            // finger actually re-enters range, instead of waiting out
            // whatever was left of the interval from last time.
            timeSinceLastProximityTick = .infinity
            return
        }

        timeSinceLastProximityTick += 1.0 / 60.0
        if timeSinceLastProximityTick >= Self.proximityTapInterval {
            timeSinceLastProximityTick = 0
            haptics.playProximityTick()
        }
    }

    // Called when the finger lifts off, whether that lift ends a search
    // drag or is itself the quick confirm-tap. `wasTap` tells us which.
    func handleLift(at point: CGPoint, wasTap: Bool) {
        guard phase == .playing else { return }

        if wasTap,
           let anchor = armedPopLocation,
           let expiresAt = armedPopExpiresAt,
           Date() < expiresAt,
           hypot(anchor.x - point.x, anchor.y - point.y) <= Self.popConfirmRadius {
            attemptPop(at: anchor)
            armedPopLocation = nil
            armedPopExpiresAt = nil
        } else {
            armedPopLocation = point
            armedPopExpiresAt = Date().addingTimeInterval(Self.popConfirmWindow)
        }
    }

    private func attemptPop(at point: CGPoint) {
        guard let index = bubbles.firstIndex(where: {
            hypot($0.position.x - point.x, $0.position.y - point.y) <= Self.popRadius
        }) else { return }

        let poppedPosition = bubbles[index].position
        bubbles.remove(at: index)
        bubbles.append(spawnBubble())
        score += 1
        timeRemaining = min(timeRemaining + Self.bonusPerPop, Self.startingTime + 60)
        haptics.playPop()
        sounds.playPop()
        popEffects.append(PopEffect(position: poppedPosition, createdAt: Date()))
    }

    private func tick(dt: Double) {
        guard phase == .playing else { return }

        timeRemaining = max(0, timeRemaining - dt)

        let secondsLeft = Int(timeRemaining.rounded(.up))
        if secondsLeft <= Self.warningThreshold, secondsLeft != lastWarningSecond, secondsLeft > 0 {
            lastWarningSecond = secondsLeft
            haptics.playTimeWarning()
            // An audible tick alongside the haptic — otherwise the
            // countdown warning and a bubble pop feel too similar to
            // tell apart by feel alone.
            sounds.playTick()
        }

        if timeRemaining <= 0 {
            endRound()
            return
        }

        for i in bubbles.indices {
            bubbles[i].position.x += bubbles[i].velocity.dx * dt
            bubbles[i].position.y += bubbles[i].velocity.dy * dt
            if bubbles[i].position.x < 20 || bubbles[i].position.x > playfield.width - 20 {
                bubbles[i].velocity.dx *= -1
            }
            if bubbles[i].position.y < 20 || bubbles[i].position.y > playfield.height - 20 {
                bubbles[i].velocity.dy *= -1
            }
        }

        let now = Date()
        bubbles.removeAll { $0.expiresAt <= now }
        while bubbles.count < Self.targetBubbleCount {
            bubbles.append(spawnBubble())
        }

        let effectCutoff = now.addingTimeInterval(-Self.popEffectLifetime)
        popEffects.removeAll { $0.createdAt < effectCutoff }
    }

    private func endRound() {
        timer?.cancel()
        timer = nil
        armedPopLocation = nil
        armedPopExpiresAt = nil
        phase = .finished
        let isNewBest = HighScoreStore.shared.submit(Double(score), for: .bubbles)
        finalAnnouncement = "Time's up. You popped \(score) bubble\(score == 1 ? "" : "s")." + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }

    private func nearestBubble(to point: CGPoint) -> Bubble? {
        bubbles.min(by: {
            hypot($0.position.x - point.x, $0.position.y - point.y) <
            hypot($1.position.x - point.x, $1.position.y - point.y)
        })
    }

    private func spawnBubble() -> Bubble {
        let margin: CGFloat = 40
        let width = max(margin * 2 + 1, playfield.width)
        let height = max(margin * 2 + 1, playfield.height)
        let x = CGFloat.random(in: margin...(width - margin))
        let y = CGFloat.random(in: margin...(height - margin))
        let angle = Double.random(in: 0..<(2 * .pi))
        let speed = CGFloat.random(in: 25...55)
        let velocity = CGVector(dx: CGFloat(cos(angle)) * speed, dy: CGFloat(sin(angle)) * speed)
        let lifespan = Double.random(in: Self.bubbleLifespanRange)
        return Bubble(
            position: CGPoint(x: x, y: y),
            velocity: velocity,
            bornAt: Date(),
            expiresAt: Date().addingTimeInterval(lifespan)
        )
    }
}
