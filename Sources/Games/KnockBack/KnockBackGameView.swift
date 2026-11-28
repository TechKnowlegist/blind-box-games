import SwiftUI

struct KnockBackGameView: View {
    @StateObject private var engine = KnockBackEngine()
    @Environment(\.dismiss) private var dismiss
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch engine.phase {
            case .intro: introOverlay
            case .playingBack: playbackArea
            case .repeating: repeatingArea
            case .finished: finishedOverlay
            }
        }
        .onAppear { engine.presentIntro() }
        .navigationBarBackButtonHidden(engine.phase == .playingBack || engine.phase == .repeating)
    }

    private var introOverlay: some View {
        VStack(spacing: 24) {
            Text("Knock Back")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Feel the rhythm, then tap it back — same number of taps, same timing between them.")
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

    private var playbackArea: some View {
        VStack {
            Text("Listen…")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.6))
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Listen to the rhythm")
        .overlay(
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 50, height: 50)
                .scaleEffect(pulseScale)
                .accessibilityHidden(true)
        )
        .onChange(of: engine.playbackPulse) { _, _ in
            withAnimation(.easeOut(duration: 0.08)) { pulseScale = 1.4 }
            withAnimation(.easeOut(duration: 0.12).delay(0.08)) { pulseScale = 1.0 }
        }
    }

    private var repeatingArea: some View {
        VStack {
            Text("\(engine.tapsReceived)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityLabel("Tap the rhythm back")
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
