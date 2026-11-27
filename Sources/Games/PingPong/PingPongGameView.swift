import SwiftUI

struct PingPongGameView: View {
    @StateObject private var engine = PingPongEngine()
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
            Text("Ping Pong")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Hold the phone normally. Flick it forward the instant you feel the ball coming to return it.")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 32)
            Button("Start") { engine.startRound() }
                .font(.title2.bold())
                .padding()
                .background(.white, in: Capsule())
                .foregroundStyle(.black)
        }
        .padding()
    }

    private var playingArea: some View {
        VStack {
            Text("\(engine.streak)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Rally in progress. Flick your phone forward to return the ball.")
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
                .background(.white, in: Capsule())
                .foregroundStyle(.black)
            Button("Back to Menu") { dismiss() }
                .foregroundStyle(.white)
        }
    }
}
