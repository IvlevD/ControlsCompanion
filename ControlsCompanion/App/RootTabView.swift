import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ToolsView()
                .tabItem { Label("Tools", systemImage: "wrench.and.screwdriver") }

            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "book.closed") }

            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
