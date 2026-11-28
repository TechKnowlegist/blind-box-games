import SwiftUI

struct TapTapGameView: View {
    @StateObject private var engine = TapTapEngine()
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
            Text("Tap Tap")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("You'll hear a number. Tap exactly that many times before the five seconds run out.")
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

    @State private var pulseScale: CGFloat = 1.0

    private var playingArea: some View {
        VStack {
            Text("\(engine.tapCount)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .scaleEffect(pulseScale)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityLabel("Tap area")
        .accessibilityDirectTouch(true)
        .onTapGesture { engine.registerTap() }
        .onChange(of: engine.pulseID) { _, _ in
            withAnimation(.easeOut(duration: 0.1)) { pulseScale = 1.35 }
            withAnimation(.easeOut(duration: 0.15).delay(0.1)) { pulseScale = 1.0 }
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
