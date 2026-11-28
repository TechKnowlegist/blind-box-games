import SwiftUI

// Staged edits: SettingsView binds to this, not straight to SettingsValues,
// so a change only actually takes effect once the user taps Done — which is
// also how `hasUnsavedChanges` knows when to show that button at all.
@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var hapticIntensity: Double
    @Published var soundVolume: Double

    private var savedHapticIntensity: Double
    private var savedSoundVolume: Double

    init() {
        let haptic = SettingsValues.hapticIntensity
        let volume = SettingsValues.soundVolume
        hapticIntensity = haptic
        soundVolume = volume
        savedHapticIntensity = haptic
        savedSoundVolume = volume
    }

    var hasUnsavedChanges: Bool {
        hapticIntensity != savedHapticIntensity || soundVolume != savedSoundVolume
    }

    func save() {
        SettingsValues.hapticIntensity = hapticIntensity
        SettingsValues.soundVolume = soundVolume
        savedHapticIntensity = hapticIntensity
        savedSoundVolume = soundVolume
    }
}
