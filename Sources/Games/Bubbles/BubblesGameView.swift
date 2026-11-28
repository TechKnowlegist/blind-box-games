import SwiftUI

// A brief expanding, fading ring at a pop location — the one bit of visible
// feedback in an otherwise invisible game, for low-vision players as much
// as a satisfying confirmation for anyone. Bubbles themselves still never
// render.
private struct PopBurstView: View {
    @State private var expanded = false

    var body: some View {
        Circle()
            .stroke(Color.white.opacity(expanded ? 0 : 0.85), lineWidth: 3)
            .frame(width: expanded ? 70 : 10, height: expanded ? 70 : 10)
            .onAppear {
                withAnimation(.easeOut(duration: 0.5)) {
                    expanded = true
                }
            }
    }
}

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
            Text("Drag to search. Lift, then tap that spot to pop. Thirty seconds on the clock — every pop buys you one more.")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 32)
            Button("Start") {
                engine.startRound(in: pendingSize)
            }
            .font(.title2.bold())
            .padding()
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .accessibilityHint("Starts the thirty second round")
        }
        .padding()
    }

    private var playingCanvas: some View {
        ZStack {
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
            .accessibilityLabel("Bubble search area. Drag to search, then tap where you felt the buzz to pop.")
            .accessibilityDirectTouch(true)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        engine.updateFinger(at: value.location)
                    }
                    .onEnded { value in
                        let isTap = abs(value.translation.width) < 12 && abs(value.translation.height) < 12
                        engine.handleLift(at: value.location, wasTap: isTap)
                    }
            )

            ForEach(engine.popEffects) { effect in
                PopBurstView()
                    .position(effect.position)
                    .allowsHitTesting(false)
            }
        }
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
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            Button("Back to Menu") {
                dismiss()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
        }
    }
}
