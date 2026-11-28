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
            Text("Hold the phone normally. Wait until the ball's actually close, then flick it forward. Too early and you'll swing and miss.")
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

    @State private var hitFlash: CGFloat = 1.0

    private var playingArea: some View {
        VStack(spacing: 28) {
            Text("\(engine.streak)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Circle()
                .fill(engine.isHittable ? Color.white : Color.white.opacity(0.25))
                .frame(
                    width: 36 + CGFloat(engine.approachProgress) * 70,
                    height: 36 + CGFloat(engine.approachProgress) * 70
                )
                .scaleEffect(hitFlash)
                .accessibilityHidden(true)
            Spacer()
        }
        .padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Rally in progress. Flick your phone forward to return the ball.")
        .onChange(of: engine.hitPulse) { _, _ in
            withAnimation(.easeOut(duration: 0.1)) { hitFlash = 1.6 }
            withAnimation(.easeOut(duration: 0.15).delay(0.1)) { hitFlash = 1.0 }
        }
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
