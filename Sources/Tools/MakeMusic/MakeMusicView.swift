import SwiftUI

struct MakeMusicView: View {
    @StateObject private var engine = MakeMusicEngine()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tempo: \(Int(engine.tempoBPM)) BPM")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Slider(value: $engine.tempoBPM, in: 60...200, step: 1)
                }
                .padding(.horizontal)

                VStack(spacing: 14) {
                    ForEach(MakeMusicEngine.Voice.allCases) { voice in
                        voiceRow(voice)
                    }
                }
                .padding(.horizontal)

                HStack(spacing: 16) {
                    Button(engine.isPlaying ? "Stop" : "Play") {
                        engine.togglePlayback()
                    }
                    .font(.title2.bold())
                    .padding()
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(.capsule)

                    Button("Clear") {
                        engine.clear()
                    }
                    .padding()
                    .buttonStyle(.glass)
                    .buttonBorderShape(.capsule)
                }
            }
            .padding(.vertical, 24)
        }
        .background(
            LinearGradient(
                colors: [Color.black, Color(red: 0.03, green: 0.14, blue: 0.11)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle("Make Music")
    }

    private func voiceRow(_ voice: MakeMusicEngine.Voice) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(voice.label)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
            HStack(spacing: 8) {
                ForEach(0..<MakeMusicEngine.stepCount, id: \.self) { step in
                    stepCell(voice, step: step)
                }
            }
        }
    }

    private func stepCell(_ voice: MakeMusicEngine.Voice, step: Int) -> some View {
        let isOn = engine.isOn(voice, step: step)
        let isCurrent = engine.isPlaying && engine.currentStep == step

        return Button {
            engine.toggle(voice, step: step)
        } label: {
            RoundedRectangle(cornerRadius: 8)
                .fill(isOn ? AppAccent.color : Color.white.opacity(0.08))
                .frame(height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isCurrent ? Color.white : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(voice.label), step \(step + 1), \(isOn ? "on" : "off")")
    }
}
