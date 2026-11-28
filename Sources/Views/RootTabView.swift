import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            GameMenuView()
                .tabItem {
                    Label("Games", systemImage: "gamecontroller.fill")
                }
            ScoresView()
                .tabItem {
                    Label("Scores", systemImage: "trophy.fill")
                }
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
            ToolsHomeView()
                .tabItem {
                    Label("Tools", systemImage: "wrench.and.screwdriver.fill")
                }
        }
        .tint(AppAccent.color)
    }
}
