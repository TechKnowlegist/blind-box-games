import CoreMotion
import Foundation

// Wraps CMMotionManager for the two motion-based inputs these games need.
// Neither needs a permission prompt or Info.plist entry — that's only
// required for activity/step tracking (CMMotionActivityManager/CMPedometer),
// not raw accelerometer/gyroscope/deviceMotion.
final class MotionConductor {
    private let manager = CMMotionManager()
    private var referenceYaw: Double?

    var isAvailable: Bool { manager.isDeviceMotionAvailable }

    /// Reports rotation around the vertical axis relative to wherever the
    /// phone was pointed when this was called — not an absolute compass
    /// heading, so it needs no magnetometer calibration.
    func startRelativeRotation(updateInterval: TimeInterval = 1.0 / 30.0, onUpdate: @escaping (Double) -> Void) {
        guard manager.isDeviceMotionAvailable else { return }
        referenceYaw = nil
        manager.deviceMotionUpdateInterval = updateInterval
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let yaw = motion.attitude.yaw
            if self.referenceYaw == nil { self.referenceYaw = yaw }
            var delta = yaw - (self.referenceYaw ?? yaw)
            while delta > .pi { delta -= 2 * .pi }
            while delta < -.pi { delta += 2 * .pi }
            onUpdate(delta)
        }
    }

    /// Fires on a sudden spike in device acceleration — a forward flick —
    /// with a short cooldown so one flick can't register twice.
    func startFlickDetection(threshold: Double = 1.8, cooldown: TimeInterval = 0.35, onFlick: @escaping () -> Void) {
        guard manager.isDeviceMotionAvailable else { return }
        var lastFlick = Date.distantPast
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        manager.startDeviceMotionUpdates(to: .main) { motion, _ in
            guard let motion else { return }
            let a = motion.userAcceleration
            let magnitude = (a.x * a.x + a.y * a.y + a.z * a.z).squareRoot()
            if magnitude >= threshold, Date().timeIntervalSince(lastFlick) > cooldown {
                lastFlick = Date()
                onFlick()
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        referenceYaw = nil
    }
}
