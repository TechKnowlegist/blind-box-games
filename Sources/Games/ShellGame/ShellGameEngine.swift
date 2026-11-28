import Foundation

enum ShellZone: CaseIterable {
    case left, middle, right

    var pan: Float {
        switch self {
        case .left: return -0.9
        case .middle: return 0
        case .right: return 0.9
        }
    }

    var spokenName: String {
        switch self {
        case .left: return "left"
        case .middle: return "middle"
        case .right: return "right"
        }
    }
}

@MainActor
final class ShellGameEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case shuffling
        case guessing
        case finished
    }

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var score: Int = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()

    private var ballZone: ShellZone = .middle
    private var shuffleCount: Int { min(3 + score, 9) }

    func presentIntro() {
        phase = .intro
        speech.speak("Shell Game. I'll tell you where the ball starts, then shuffle it between left, middle, and right. Listen for the moves, then tap where you think it ended up.")
    }

    func startRound() {
        score = 0
        beginRound()
    }

    private func beginRound() {
        ballZone = ShellZone.allCases.randomElement() ?? .middle
        phase = .shuffling
        speech.speak("Starting \(ballZone.spokenName).")
        sounds.playBeep(frequency: 600, duration: 0.1, pan: ballZone.pan)
        performShuffles(remaining: shuffleCount)
    }

    private func performShuffles(remaining: Int) {
        guard remaining > 0 else {
            phase = .guessing
            speech.speak("Where is it?")
            return
        }
        let from = ballZone
        let to = ShellZone.allCases.filter { $0 != from }.randomElement() ?? .middle
        ballZone = to

        sounds.playBeep(frequency: 500, duration: 0.08, pan: from.pan)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.sounds.playBeep(frequency: 500, duration: 0.08, pan: to.pan)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { [weak self] in
            self?.performShuffles(remaining: remaining - 1)
        }
    }

    func guess(_ zone: ShellZone) {
        guard phase == .guessing else { return }
        if zone == ballZone {
            score += 1
            sounds.playSuccess()
            haptics.playTransient(intensity: 0.7, sharpness: 0.6)
            speech.speak("Correct. \(score) in a row.")
            beginRound()
        } else {
            sounds.playFailure()
            phase = .finished
            let isNewBest = HighScoreStore.shared.submit(Double(score), for: .shellGame)
            finalAnnouncement = "Wrong — it was \(ballZone.spokenName). You got \(score) right in a row." + (isNewBest ? " New best!" : "")
            speech.speak(finalAnnouncement)
        }
    }
}
