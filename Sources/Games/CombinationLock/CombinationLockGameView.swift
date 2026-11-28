import SwiftUI

struct CombinationLockGameView: View {
    @StateObject private var engine = CombinationLockEngine()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch engine.phase {
            case .intro: introOverlay
            case .playing: playingArea
            case .finished: finishedOverlay
            }
        }
        .onAppear { engine.presentIntro() }
        .navigationBarBackButtonHidden(engine.phase == .playing)
    }

    private var introOverlay: some View {
        VStack(spacing: 24) {
            Text("Combination Lock")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Rotate your phone. Feel for the strong click, hold three seconds, three times — as fast as you can.")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 32)
            Button("Start") { engine.startRound() }
                .font(.title2.bold())
                .padding()
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.capsule)
        }
        .padding()
    }

    private var playingArea: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("\(engine.numbersCracked) / \(CombinationLockEngine.totalNumbers)")
                .font(.title.monospacedDigit())
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            ProgressView(value: engine.holdProgress)
                .frame(width: 160)
                .tint(.white)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Rotate your phone to feel for clicks")
    }

    private var finishedOverlay: some View {
        VStack(spacing: 20) {
            Text(engine.finalAnnouncement)
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
            Button("Play Again") { engine.startRound() }
                .font(.title2.bold())
                .padding()
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.capsule)
            Button("Back to Menu") { dismiss() }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
        }
    }
}
