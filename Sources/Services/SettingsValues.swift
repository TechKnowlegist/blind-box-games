import Foundation

// Plain, actor-isolation-free storage: HapticsConductor and SoundEffects
// are not @MainActor, so they read the current multiplier straight from
// here rather than from the @MainActor SettingsViewModel. UserDefaults is
// thread-safe, so this is safe to read from anywhere.
enum SettingsValues {
    private static let defaults = UserDefaults.standard
    private static let hapticKey = "bbg.settings.hapticIntensity"
    private static let volumeKey = "bbg.settings.soundVolume"

    static var hapticIntensity: Double {
        get { defaults.object(forKey: hapticKey) as? Double ?? 1.0 }
        set { defaults.set(newValue, forKey: hapticKey) }
    }

    static var soundVolume: Double {
        get { defaults.object(forKey: volumeKey) as? Double ?? 1.0 }
        set { defaults.set(newValue, forKey: volumeKey) }
    }
}
