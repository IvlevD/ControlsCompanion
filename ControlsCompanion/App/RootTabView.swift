import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ToolsView()
                .tabItem { Label("Test Equipment", systemImage: "wrench.and.screwdriver") }

            DeviceHistoryView()
                .tabItem { Label("Job Notes", systemImage: "list.bullet.clipboard.fill") }

            UtilitiesView()
                .tabItem { Label("Utilities", systemImage: "function") }

            TroubleshootingView()
                .tabItem { Label("Troubleshoot", systemImage: "stethoscope") }

            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }

            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "book.closed") }

            TeamView()
                .tabItem { Label("Team", systemImage: "person.3.fill") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
