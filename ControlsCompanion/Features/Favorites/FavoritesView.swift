import SwiftUI
import CoreData

struct FavoritesView: View {
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $selectedTab) {
                    Text("Saved").tag(0)
                    Text("My Notes").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if selectedTab == 0 {
                    SavedItemsView()
                } else {
                    NotesListView()
                }
            }
            .navigationTitle("Favorites")
            .navigationDestination(for: Note.self) { note in
                NoteEditorView(note: note)
            }
        }
    }
}

// MARK: - Saved Items

private struct SavedItemsView: View {
    @FetchRequest(fetchRequest: FavoriteItem.fetchAll()) private var favorites
    @Environment(\.managedObjectContext) private var context

    var body: some View {
        if favorites.isEmpty {
            ContentUnavailableView(
                "No Saved Items",
                systemImage: "star",
                description: Text("Tap ⭐ on any tool or glossary term to save it here.")
            )
        } else {
            List {
                ForEach(favorites) { item in
                    HStack(spacing: 12) {
                        Image(systemName: item.sourceType == "tool" ? "wrench.and.screwdriver" : "book.closed")
                            .foregroundStyle(.secondary)
                            .frame(width: 24)
                        Text(item.title)
                    }
                }
                .onDelete { offsets in
                    offsets.forEach { context.delete(favorites[$0]) }
                    try? context.save()
                }
            }
        }
    }
}

// MARK: - Notes List

private struct NotesListView: View {
    @FetchRequest(fetchRequest: Note.fetchAll()) private var notes
    @Environment(\.managedObjectContext) private var context
    @State private var showingNewNote = false

    var body: some View {
        Group {
            if notes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Add personal notes for quick field reference.")
                )
            } else {
                List {
                    ForEach(notes) { note in
                        NavigationLink(value: note) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(note.title).fontWeight(.medium)
                                Text(note.content)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .onDelete { offsets in
                        offsets.forEach { context.delete(notes[$0]) }
                        try? context.save()
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showingNewNote = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingNewNote) {
            NoteEditorView()
        }
    }
}
