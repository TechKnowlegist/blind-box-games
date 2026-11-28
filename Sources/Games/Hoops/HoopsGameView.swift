import SwiftUI

struct HoopsGameView: View {
    @StateObject private var engine = HoopsEngine()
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
            Text("Hoops")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Feel the pulse swing stronger, then weaker, back and forth. Tap right at its strongest to shoot.")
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
        VStack(spacing: 20) {
            Text("\(engine.streak)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
            ProgressView(value: engine.meterLevel)
                .frame(width: 200)
                .tint(.white)
                .accessibilityHidden(true)
            Spacer()
        }
        .padding(.top, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityLabel("Tap to shoot when the pulse feels strongest")
        .accessibilityDirectTouch(true)
        .onTapGesture { engine.shoot() }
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
