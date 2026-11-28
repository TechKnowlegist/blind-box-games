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
        GameEntry(
            title: "Tap Tap",
            subtitle: "Tap the exact number you're told, before time's up",
            destination: AnyView(TapTapGameView())
        ),
        GameEntry(
            title: "Combination Lock",
            subtitle: "Rotate to feel the clicks, hold on the right one",
            destination: AnyView(CombinationLockGameView())
        ),
        GameEntry(
            title: "Ping Pong",
            subtitle: "Flick your phone to return the ball, keep the rally going",
            destination: AnyView(PingPongGameView())
        ),
        GameEntry(
            title: "Echo Hallway",
            subtitle: "Listen to the echo, step forward only when it's clear",
            destination: AnyView(EchoHallwayGameView())
        ),
        GameEntry(
            title: "Heartbeat",
            subtitle: "Hold still, tap the instant the rhythm changes",
            destination: AnyView(HeartbeatGameView())
        ),
        GameEntry(
            title: "Shell Game",
            subtitle: "Track the ball through the shuffle by ear",
            destination: AnyView(ShellGameView())
        ),
        GameEntry(
            title: "Hoops",
            subtitle: "Tap when the pulse feels strongest to make the shot",
            destination: AnyView(HoopsGameView())
        ),
        GameEntry(
            title: "Knock Back",
            subtitle: "Feel the rhythm, then tap it back — count and timing both",
            destination: AnyView(KnockBackGameView())
        ),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    ForEach(games) { game in
                        NavigationLink(destination: game.destination) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(game.title)
                                    .font(.headline)
                                Text(game.subtitle)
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
            .navigationTitle("Blind Box Games")
        }
    }
}
