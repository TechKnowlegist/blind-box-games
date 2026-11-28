import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Haptics") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Haptic Intensity")
                        Slider(value: $viewModel.hapticIntensity, in: 0...1)
                    }
                }
                Section("Sound") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sound Volume")
                        Slider(value: $viewModel.soundVolume, in: 0...1)
                    }
                }
                Section {
                    Button("Reset All High Scores", role: .destructive) {
                        showResetConfirmation = true
                    }
                    .buttonStyle(.glass)
                }
            }
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(
                    colors: [Color.black, Color(red: 0.03, green: 0.14, blue: 0.11)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Settings")
            .toolbar {
                if viewModel.hasUnsavedChanges {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            viewModel.save()
                        }
                        .buttonStyle(.glassProminent)
                    }
                }
            }
            .confirmationDialog(
                "Reset all high scores?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    HighScoreStore.shared.resetAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This clears your best score in every game. This can't be undone.")
            }
        }
    }
}
