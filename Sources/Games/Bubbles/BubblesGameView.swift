import SwiftUI

struct BubblesGameView: View {
    @StateObject private var engine = BubblesEngine()
    @Environment(\.dismiss) private var dismiss
    @State private var pendingSize: CGSize = .zero

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black.ignoresSafeArea()

                switch engine.phase {
                case .intro:
                    introOverlay
                case .playing:
                    playingCanvas
                case .finished:
                    finishedOverlay
                }
            }
            .onAppear {
                pendingSize = proxy.size
                engine.presentIntro()
            }
        }
        .navigationBarBackButtonHidden(engine.phase == .playing)
    }

    private var introOverlay: some View {
        VStack(spacing: 24) {
            Text("Bubbles")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("Drag to search. Tap to pop. Thirty seconds on the clock — every pop buys you one more.")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 32)
            Button("Start") {
                engine.startRound(in: pendingSize)
            }
            .font(.title2.bold())
            .padding()
            .background(.white, in: Capsule())
            .foregroundStyle(.black)
            .accessibilityHint("Starts the thirty second round")
        }
        .padding()
    }

    private var playingCanvas: some View {
        VStack {
            Text(timeString)
                .font(.title.monospacedDigit())
                .foregroundStyle(.white)
                .padding(.top, 8)
                .accessibilityHidden(true)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .accessibilityLabel("Bubble search area. Drag to search, lift your finger to pop.")
        .accessibilityDirectTouch(true)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    engine.updateFinger(at: value.location)
                }
                .onEnded { value in
                    engine.attemptPop(at: value.location)
                }
        )
    }

    private var timeString: String {
        String(format: "%.0f", engine.timeRemaining.rounded(.up))
    }

    private var finishedOverlay: some View {
        VStack(spacing: 20) {
            Text(engine.finalAnnouncement)
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
            Button("Play Again") {
                engine.startRound(in: pendingSize)
            }
            .font(.title2.bold())
            .padding()
            .background(.white, in: Capsule())
            .foregroundStyle(.black)
            Button("Back to Menu") {
                dismiss()
            }
            .foregroundStyle(.white)
        }
    }
}
