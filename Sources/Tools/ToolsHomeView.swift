import SwiftUI

struct ToolsHomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    NavigationLink(destination: MakeMusicView()) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Make Music")
                                .font(.headline)
                            Text("Tap out a rhythm on a simple step sequencer — heard and felt")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.roundedRectangle(radius: 20))
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.black, Color(red: 0.03, green: 0.14, blue: 0.11)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Tools")
        }
    }
}
