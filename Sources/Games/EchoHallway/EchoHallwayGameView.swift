import SwiftUI

struct EchoHallwayGameView: View {
    @StateObject private var engine = EchoHallwayEngine()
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
            Text("Echo Hallway")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Listen to the ping. A higher, quicker echo means a closer wall. Tap to step forward only when it sounds clear.")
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
        VStack {
            Text("\(engine.segmentsPassed)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityLabel("Tap to step forward")
        .accessibilityDirectTouch(true)
        .onTapGesture { engine.step() }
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
