import SwiftUI

struct HeartbeatGameView: View {
    @StateObject private var engine = HeartbeatEngine()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch engine.phase {
            case .intro: introOverlay
            case .waiting, .changed: listeningArea
            case .finished: finishedOverlay
            }
        }
        .onAppear { engine.presentIntro() }
        .navigationBarBackButtonHidden(engine.phase == .waiting || engine.phase == .changed)
    }

    private var introOverlay: some View {
        VStack(spacing: 24) {
            Text("Heartbeat")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Hold still. Feel the beat. Tap the moment it changes rhythm — not before.")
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

    private var listeningArea: some View {
        Color.black
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .accessibilityLabel("Listening. Tap the instant the rhythm changes.")
            .accessibilityDirectTouch(true)
            .onTapGesture { engine.registerTap() }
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
