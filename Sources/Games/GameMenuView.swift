import SwiftUI

private struct GameEntry: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let destination: AnyView
}

struct GameMenuView: View {
    // Add a new entry here as each new game gets built — this is the
    // whole "add a game to the menu" step going forward.
    private let games: [GameEntry] = [
        GameEntry(
            title: "Bubbles",
            subtitle: "Find and pop hidden bubbles before time runs out",
            destination: AnyView(BubblesGameView())
        ),
    ]

    var body: some View {
        NavigationStack {
            List(games) { game in
                NavigationLink(destination: game.destination) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(game.title)
                            .font(.headline)
                        Text(game.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("Blind Box Games")
        }
    }
}
