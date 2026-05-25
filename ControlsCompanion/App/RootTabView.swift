import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ToolsView()
                .tabItem { Label("Test Equipment", systemImage: "wrench.and.screwdriver") }

            DeviceHistoryView()
                .tabItem { Label("Plant Browser", systemImage: "list.bullet.clipboard.fill") }

            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }

            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "book.closed") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
