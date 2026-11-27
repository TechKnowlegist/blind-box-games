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

    static let startingTime: Double = 30
    static let bonusPerPop: Double = 1
    static let warningThreshold: Int = 5
    static let targetBubbleCount = 4
    static let bubbleLifespanRange: ClosedRange<Double> = 4...9
    static let sensingRadius: CGFloat = 130
    static let popRadius: CGFloat = 36
    static let minTickInterval: Double = 0.05
    static let maxTickInterval: Double = 0.55

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var bubbles: [Bubble] = []
    @Published private(set) var timeRemaining: Double = BubblesEngine.startingTime
    @Published private(set) var score: Int = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private var playfield: CGSize = .zero
    private var lastWarningSecond = Int.max
    private var timeSinceLastProximityTick: Double = .infinity
    private var timer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Bubbles. Drag your finger around the screen. When the buzzing gets stronger, a bubble is close. Tap to pop it. Each pop adds a second to your time. You have thirty seconds. Starting now.")
    }

    func startRound(in size: CGSize) {
        playfield = size
        bubbles = (0..<Self.targetBubbleCount).map { _ in spawnBubble() }
        timeRemaining = Self.startingTime
        score = 0
        lastWarningSecond = Int.max
        timeSinceLastProximityTick = .infinity
        phase = .playing

        timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick(dt: 1.0 / 60.0) }
    }

    func updateFinger(at point: CGPoint) {
        guard phase == .playing, let nearest = nearestBubble(to: point) else { return }
        let distance = hypot(nearest.position.x - point.x, nearest.position.y - point.y)
        guard distance <= Self.sensingRadius else { return }

        let closeness = 1 - Double(distance / Self.sensingRadius)
        timeSinceLastProximityTick += 1.0 / 60.0
        let requiredInterval = Self.maxTickInterval - (Self.maxTickInterval - Self.minTickInterval) * closeness
        if timeSinceLastProximityTick >= requiredInterval {
            timeSinceLastProximityTick = 0
            haptics.playProximityTick(normalizedCloseness: closeness)
        }
    }

    func attemptPop(at point: CGPoint) {
        guard phase == .playing else { return }
        guard let index = bubbles.firstIndex(where: {
            hypot($0.position.x - point.x, $0.position.y - point.y) <= Self.popRadius
        }) else { return }

        bubbles.remove(at: index)
        bubbles.append(spawnBubble())
        score += 1
        timeRemaining = min(timeRemaining + Self.bonusPerPop, Self.startingTime + 60)
        haptics.playPop()
    }

    private func tick(dt: Double) {
        guard phase == .playing else { return }

        timeRemaining = max(0, timeRemaining - dt)

        let secondsLeft = Int(timeRemaining.rounded(.up))
        if secondsLeft <= Self.warningThreshold, secondsLeft != lastWarningSecond, secondsLeft > 0 {
            lastWarningSecond = secondsLeft
            haptics.playTimeWarning()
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
    }

    private func endRound() {
        timer?.cancel()
        timer = nil
        phase = .finished
        finalAnnouncement = "Time's up. You popped \(score) bubble\(score == 1 ? "" : "s")."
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
