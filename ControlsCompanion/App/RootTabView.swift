import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ToolsView()
                .tabItem { Label("Tools", systemImage: "wrench.and.screwdriver") }

            DeviceHistoryView()
                .tabItem { Label("Device History", systemImage: "list.bullet.clipboard.fill") }

            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "book.closed") }

            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
