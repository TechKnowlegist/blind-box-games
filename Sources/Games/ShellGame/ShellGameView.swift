import SwiftUI

struct ShellGameView: View {
    @StateObject private var engine = ShellGameEngine()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch engine.phase {
            case .intro: introOverlay
            case .shuffling, .guessing: playingArea
            case .finished: finishedOverlay
            }
        }
        .onAppear { engine.presentIntro() }
        .navigationBarBackButtonHidden(engine.phase == .shuffling || engine.phase == .guessing)
    }

    private var introOverlay: some View {
        VStack(spacing: 24) {
            Text("Shell Game")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("The ball starts somewhere, then shuffles between left, middle, and right. Track it by ear, then tap where it ended up.")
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
            Text("\(engine.score)")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityHidden(true)
                .padding(.top, 24)
            Spacer()
            HStack(spacing: 0) {
                zoneButton(.left, label: "Left")
                Divider().background(Color.white.opacity(0.3))
                zoneButton(.middle, label: "Middle")
                Divider().background(Color.white.opacity(0.3))
                zoneButton(.right, label: "Right")
            }
            .frame(maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func zoneButton(_ zone: ShellZone, label: String) -> some View {
        Rectangle()
            .fill(Color.black)
            .contentShape(Rectangle())
            .accessibilityLabel(label)
            .accessibilityDirectTouch(true)
            .onTapGesture { engine.guess(zone) }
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
