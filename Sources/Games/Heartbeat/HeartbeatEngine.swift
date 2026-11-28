import Foundation
import Combine

@MainActor
final class HeartbeatEngine: ObservableObject {
    enum Phase: Equatable {
        case intro
        case waiting
        case changed
        case finished
    }

    static let normalInterval: Double = 0.8
    static let changedInterval: Double = 0.3
    static let minDelay: Double = 3
    static let maxDelay: Double = 8

    @Published private(set) var phase: Phase = .intro
    @Published private(set) var finalAnnouncement: String = ""

    private let haptics = HapticsConductor()
    private let speech = SpeechAnnouncer()
    private let sounds = SoundEffects()

    private var beatTimer: AnyCancellable?
    private var changeWorkItem: DispatchWorkItem?
    private var changedAt: Date?
    private var currentInterval: Double = HeartbeatEngine.normalInterval

    func presentIntro() {
        phase = .intro
        speech.speak("Heartbeat. Hold still and feel the beat. The instant the rhythm changes, tap. Tap too early and you lose.")
    }

    func startRound() {
        phase = .waiting
        changedAt = nil
        currentInterval = Self.normalInterval
        startBeating()
        let delay = Double.random(in: Self.minDelay...Self.maxDelay)
        let work = DispatchWorkItem { [weak self] in self?.triggerChange() }
        changeWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func startBeating() {
        beatTimer?.cancel()
        beatTimer = Timer.publish(every: currentInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.playBeat() }
    }

    private func playBeat() {
        haptics.playTransient(intensity: 0.5, sharpness: 0.3)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.haptics.playTransient(intensity: 0.4, sharpness: 0.3)
        }
    }

    private func triggerChange() {
        guard phase == .waiting else { return }
        phase = .changed
        changedAt = Date()
        currentInterval = Self.changedInterval
        startBeating()
    }

    func registerTap() {
        switch phase {
        case .waiting:
            endRound(reactionTime: nil, tooEarly: true)
        case .changed:
            let reaction = Date().timeIntervalSince(changedAt ?? Date())
            endRound(reactionTime: reaction, tooEarly: false)
        default:
            break
        }
    }

    private func endRound(reactionTime: Double?, tooEarly: Bool) {
        beatTimer?.cancel()
        changeWorkItem?.cancel()
        phase = .finished
        if tooEarly {
            sounds.playFailure()
            finalAnnouncement = "Too early. The rhythm hadn't changed yet."
        } else if let reactionTime {
            sounds.playSuccess()
            let isNewBest = HighScoreStore.shared.submit(reactionTime, for: .heartbeat)
            finalAnnouncement = String(format: "%.2f seconds.", reactionTime) + (isNewBest ? " New best!" : "")
        }
        speech.speak(finalAnnouncement)
    }
}
