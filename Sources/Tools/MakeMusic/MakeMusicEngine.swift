import Foundation
import Combine

@MainActor
final class MakeMusicEngine: ObservableObject {
    enum Voice: Int, CaseIterable, Identifiable {
        case kick, snare, hihat
        var id: Int { rawValue }

        var label: String {
            switch self {
            case .kick: return "Kick"
            case .snare: return "Snare"
            case .hihat: return "Hi-Hat"
            }
        }
    }

    static let stepCount = 8

    @Published private(set) var isPlaying = false
    @Published private(set) var currentStep = 0
    @Published var tempoBPM: Double = 120
    @Published var grid: [[Bool]] = Array(
        repeating: Array(repeating: false, count: MakeMusicEngine.stepCount),
        count: Voice.allCases.count
    )

    private let sounds = SoundEffects()
    private let haptics = HapticsConductor()
    private var timer: AnyCancellable?

    func toggle(_ voice: Voice, step: Int) {
        grid[voice.rawValue][step].toggle()
    }

    func isOn(_ voice: Voice, step: Int) -> Bool {
        grid[voice.rawValue][step]
    }

    func togglePlayback() {
        isPlaying ? stop() : play()
    }

    func play() {
        guard !isPlaying else { return }
        isPlaying = true
        currentStep = 0
        reschedule()
    }

    func stop() {
        isPlaying = false
        timer?.cancel()
        timer = nil
    }

    func clear() {
        grid = Array(
            repeating: Array(repeating: false, count: Self.stepCount),
            count: Voice.allCases.count
        )
    }

    // Tempo only takes effect on the next play() — changing it mid-playback
    // restarts the timer at the new rate the next time Play is tapped.
    private func reschedule() {
        let eighthNoteInterval = 60.0 / tempoBPM / 2
        timer?.cancel()
        timer = Timer.publish(every: eighthNoteInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.advanceStep() }
    }

    private func advanceStep() {
        for voice in Voice.allCases where grid[voice.rawValue][currentStep] {
            play(voice)
        }
        currentStep = (currentStep + 1) % Self.stepCount
    }

    private func play(_ voice: Voice) {
        switch voice {
        case .kick:
            sounds.playTone(startFrequency: 150, endFrequency: 60, duration: 0.15, volume: 0.6)
            haptics.playTransient(intensity: 1.0, sharpness: 0.3)
        case .snare:
            sounds.playTone(startFrequency: 1000, endFrequency: 400, duration: 0.1, volume: 0.5)
            haptics.playTransient(intensity: 0.7, sharpness: 0.6)
        case .hihat:
            sounds.playTone(startFrequency: 3000, endFrequency: 3000, duration: 0.03, volume: 0.3)
            haptics.playTransient(intensity: 0.3, sharpness: 0.9)
        }
    }
}
