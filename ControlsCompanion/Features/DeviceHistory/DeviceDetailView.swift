import SwiftUI
import CoreData

struct DeviceDetailView: View {
    let device: PlantDevice
    @FetchRequest private var entries: FetchedResults<HistoryEntry>
    @Environment(\.managedObjectContext) private var context
    @State private var showingAddEntry = false
    @State private var entryToEdit: HistoryEntry?

    init(device: PlantDevice) {
        self.device = device
        _entries = FetchRequest(fetchRequest: HistoryEntry.fetchAll(deviceID: device.id))
    }

    var body: some View {
        Group {
            if entries.isEmpty {
                ContentUnavailableView(
                    "No History",
                    systemImage: "clock.badge.plus",
                    description: Text("Tap + to log the first entry for this device.")
                )
            } else {
                List {
                    ForEach(entries) { entry in
                        HistoryEntryRow(entry: entry)
                            .contentShape(Rectangle())
                            .onTapGesture { entryToEdit = entry }
                    }
                    .onDelete { offsets in
                        offsets.forEach {
                            let id = entries[$0].id
                            PhotoStorage.delete(entryID: id)
                            AttributionStore.remove(entryID: id)
                            context.delete(entries[$0])
                        }
                        try? context.save()
                    }
                }
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddEntry = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddEntry) {
            HistoryEntryEditorView(deviceID: device.id)
        }
        .sheet(item: $entryToEdit) { entry in
            HistoryEntryEditorView(deviceID: device.id, entry: entry)
        }
    }
}

// MARK: - History Entry Row

struct HistoryEntryRow: View {
    let entry: HistoryEntry
    @State private var photos: [UIImage] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.title)
                    .font(.subheadline.bold())
                Spacer()
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !photos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(photos.indices, id: \.self) { i in
                            Image(uiImage: photos[i])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            HStack(spacing: 8) {
                Text(relativeDate(entry.date))
                    .font(.caption2.bold())
                    .foregroundStyle(.cyan)

                if let attr = AttributionStore.attribution(for: entry.id) {
                    Text("· by \(attr.name)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            photos = PhotoStorage.load(entryID: entry.id)
        }
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
