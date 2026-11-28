import Foundation
import Combine

enum GameID: String, CaseIterable, Identifiable {
    case bubbles, tapTap, combinationLock, pingPong, echoHallway, heartbeat, shellGame, hoops, knockBack

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bubbles: return "Bubbles"
        case .tapTap: return "Tap Tap"
        case .combinationLock: return "Combination Lock"
        case .pingPong: return "Ping Pong"
        case .echoHallway: return "Echo Hallway"
        case .heartbeat: return "Heartbeat"
        case .shellGame: return "Shell Game"
        case .hoops: return "Hoops"
        case .knockBack: return "Knock Back"
        }
    }

    // Whether a lower raw value is the better result for this game —
    // true for the two timed games and Tap Tap's miss-distance.
    var lowerIsBetter: Bool {
        switch self {
        case .combinationLock, .heartbeat, .tapTap: return true
        default: return false
        }
    }

    func formattedScore(_ raw: Double) -> String {
        switch self {
        case .combinationLock: return String(format: "%.1f sec", raw)
        case .heartbeat: return String(format: "%.2f sec", raw)
        case .tapTap: return raw == 0 ? "Exact match" : "Off by \(Int(raw))"
        case .bubbles: return "\(Int(raw)) popped"
        case .echoHallway: return "\(Int(raw)) hallway\(Int(raw) == 1 ? "" : "s")"
        case .hoops: return "\(Int(raw)) in a row"
        case .knockBack: return "\(Int(raw)) rhythm\(Int(raw) == 1 ? "" : "s")"
        case .pingPong: return "\(Int(raw)) rally"
        case .shellGame: return "\(Int(raw)) in a row"
        }
    }

    // A simple, roughly-comparable points conversion so very different raw
    // units (seconds, a count, a tap-count gap) can be summed into one
    // overall total. Not scientific — just enough that improving at any
    // one game visibly moves the total.
    func points(for raw: Double) -> Int {
        switch self {
        case .bubbles: return Int(raw) * 10
        case .echoHallway: return Int(raw) * 15
        case .hoops: return Int(raw) * 12
        case .knockBack: return Int(raw) * 20
        case .pingPong: return Int(raw) * 12
        case .shellGame: return Int(raw) * 15
        case .combinationLock: return raw > 0 ? max(0, Int(600 / raw)) : 0
        case .heartbeat: return max(0, Int(100 - raw * 150))
        case .tapTap: return max(0, 100 - Int(raw) * 10)
        }
    }
}

@MainActor
final class HighScoreStore: ObservableObject {
    static let shared = HighScoreStore()

    @Published private(set) var bestScores: [GameID: Double] = [:]

    private let defaults = UserDefaults.standard
    private let keyPrefix = "bbg.highscore."
    private let sounds = SoundEffects()
    private let haptics = HapticsConductor()

    private init() {
        for game in GameID.allCases {
            let key = keyPrefix + game.rawValue
            if defaults.object(forKey: key) != nil {
                bestScores[game] = defaults.double(forKey: key)
            }
        }
    }

    func bestScore(for game: GameID) -> Double? {
        bestScores[game]
    }

    @discardableResult
    func submit(_ raw: Double, for game: GameID) -> Bool {
        let current = bestScores[game]
        let isBetter = current == nil || (game.lowerIsBetter ? raw < current! : raw > current!)
        guard isBetter else { return false }
        bestScores[game] = raw
        defaults.set(raw, forKey: keyPrefix + game.rawValue)
        sounds.playNewRecord()
        haptics.playNewRecord()
        return true
    }

    func resetAll() {
        for game in GameID.allCases {
            defaults.removeObject(forKey: keyPrefix + game.rawValue)
        }
        bestScores = [:]
    }

    var totalPoints: Int {
        bestScores.reduce(0) { sum, entry in sum + entry.key.points(for: entry.value) }
    }
}
