import Foundation
import Combine

@MainActor
final class KnockBackEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playingBack
        case repeating
        case finished
    }

    static let startingLength = 3
    static let minGap: Double = 0.4
    static let maxGap: Double = 0.9
    // How far off a gap's timing can be and still count as a match.
    static let gapTolerance: Double = 0.3
    static let timeoutBuffer: Double = 3.0

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var roundLength: Int = KnockBackEngine.startingLength
    @Published private(set) var tapsReceived: Int = 0
    @Published private(set) var finalAnnouncement: String = ""
    @Published private(set) var playbackPulse: Int = 0

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()

    // pattern[0] is the lead-in gap before the first pulse; pattern[i] for
    // i >= 1 is the gap between pulse (i-1) and pulse i — recordedGaps
    // mirrors the same shape for the player's own taps.
    private var pattern: [Double] = []
    private var recordedGaps: [Double] = []
    private var lastTapAt: Date = .distantPast
    private var repeatingStartedAt: Date = .distantPast
    private var timeoutWorkItem: DispatchWorkItem?

    func presentIntro() {
        phase = .intro
        speech.speak("Knock Back. Feel the rhythm. Then tap it back — same number of taps, same timing between them. Get it wrong and it's over.")
    }

    func startRound() {
        roundLength = Self.startingLength
        beginPattern()
    }

    func registerTap() {
        guard phase == .repeating else { return }
        let now = Date()
        haptics.playTransient(intensity: 0.4, sharpness: 0.5)

        recordedGaps.append(
            tapsReceived == 0
                ? now.timeIntervalSince(repeatingStartedAt)
                : now.timeIntervalSince(lastTapAt)
        )
        lastTapAt = now
        tapsReceived += 1

        if tapsReceived >= pattern.count {
            evaluate()
        }
    }

    private func beginPattern() {
        pattern = (0..<roundLength).map { _ in Double.random(in: Self.minGap...Self.maxGap) }
        recordedGaps = []
        phase = .playingBack
        playback(index: 0)
    }

    private func playback(index: Int) {
        guard index < pattern.count else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.beginRepeating()
            }
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + pattern[index]) { [weak self] in
            guard let self, self.phase == .playingBack else { return }
            self.haptics.playTransient(intensity: 0.9, sharpness: 0.7)
            self.playbackPulse += 1
            self.playback(index: index + 1)
        }
    }

    private func beginRepeating() {
        phase = .repeating
        tapsReceived = 0
        recordedGaps = []
        lastTapAt = .distantPast
        repeatingStartedAt = Date()

        let totalPatternTime = pattern.reduce(0, +)
        let timeout = totalPatternTime * 2.5 + Self.timeoutBuffer
        let work = DispatchWorkItem { [weak self] in self?.handleTimeout() }
        timeoutWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: work)
    }

    private func evaluate() {
        timeoutWorkItem?.cancel()

        var matched = true
        for i in 1..<pattern.count {
            if abs(recordedGaps[i] - pattern[i]) > Self.gapTolerance {
                matched = false
                break
            }
        }

        if matched {
            sounds.playSuccess()
            haptics.playTransient(intensity: 0.7, sharpness: 0.6)
            let round = roundLength - Self.startingLength + 1
            roundLength += 1
            speech.speak("Got it. Round \(round + 1).")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                self?.beginPattern()
            }
        } else {
            endRound()
        }
    }

    private func handleTimeout() {
        guard phase == .repeating else { return }
        endRound()
    }

    private func endRound() {
        timeoutWorkItem?.cancel()
        phase = .finished
        sounds.playFailure()
        let roundsSurvived = roundLength - Self.startingLength
        let isNewBest = HighScoreStore.shared.submit(Double(roundsSurvived), for: .knockBack)
        finalAnnouncement = "Game over. You matched \(roundsSurvived) rhythm\(roundsSurvived == 1 ? "" : "s")." + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }
}
