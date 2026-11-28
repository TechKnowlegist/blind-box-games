import SwiftUI

struct ScoresView: View {
    @ObservedObject private var store = HighScoreStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("\(store.totalPoints)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                        Text("Total Points")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .glassEffect(in: RoundedRectangle(cornerRadius: 24))

                    LazyVStack(spacing: 12) {
                        ForEach(GameID.allCases) { game in
                            scoreRow(for: game)
                        }
                    }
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
            .navigationTitle("Scores")
        }
    }

    private func scoreRow(for game: GameID) -> some View {
        let best = store.bestScore(for: game)
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(game.displayName)
                    .font(.headline)
                Text(best.map(game.formattedScore) ?? "Not played yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let best {
                Text("\(game.points(for: best)) pts")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(AppAccent.color)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
        .glassEffect(in: RoundedRectangle(cornerRadius: 20))
    }
}
