import CoreGraphics
import Foundation

struct Bubble: Identifiable {
    let id = UUID()
    var position: CGPoint
    var velocity: CGVector
    let bornAt: Date
    var expiresAt: Date
}
