import Foundation
import Combine

@MainActor
final class EchoHallwayEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case playing
        case finished
    }

    static let safeThreshold: Double = 1.4
    static let pingInterval: Double = 1.0

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var segmentsPassed: Int = 0
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()

    private var currentDistance: Double = 5
    private var maxDistance: Double = 5
    private var pingTimer: AnyCancellable?

    func presentIntro() {
        phase = .intro
        speech.speak("Echo Hallway. A ping bounces off the wall ahead. The higher it sounds, and the quicker the echo comes back, the closer the wall. Tap to step forward only when it sounds clear. Step into a wall and it's over.")
    }

    func startRound() {
        segmentsPassed = 0
        maxDistance = 5
        phase = .playing
        beginSegment()
    }

    private func beginSegment() {
        currentDistance = Double.random(in: 0.5...maxDistance)
        pingTimer?.cancel()
        pingTimer = Timer.publish(every: Self.pingInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.playPing() }
        playPing()
    }

    private func playPing() {
        let closeness = 1 - min(currentDistance / maxDistance, 1)
        let frequency = 500 + closeness * 900
        let echoDelay = 0.3 - closeness * 0.25
        sounds.playBeep(frequency: frequency, duration: 0.08)
        haptics.playTransient(intensity: Float(0.2 + closeness * 0.4), sharpness: Float(closeness))
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0.05, echoDelay)) { [weak self] in
            self?.sounds.playBeep(frequency: frequency, duration: 0.06, volume: 0.25)
        }
    }

    func step() {
        guard phase == .playing else { return }
        pingTimer?.cancel()
        if currentDistance >= Self.safeThreshold {
            segmentsPassed += 1
            sounds.playSuccess()
            haptics.playTransient(intensity: 0.6, sharpness: 0.5)
            maxDistance = max(2.0, maxDistance - 0.3)
            beginSegment()
        } else {
            endRound()
        }
    }

    private func endRound() {
        pingTimer?.cancel()
        phase = .finished
        sounds.playFailure()
        haptics.playTransient(intensity: 1.0, sharpness: 1.0)
        let isNewBest = HighScoreStore.shared.submit(Double(segmentsPassed), for: .echoHallway)
        finalAnnouncement = "You walked \(segmentsPassed) hallway\(segmentsPassed == 1 ? "" : "s")." + (isNewBest ? " New best!" : "")
        speech.speak(finalAnnouncement)
    }
}
