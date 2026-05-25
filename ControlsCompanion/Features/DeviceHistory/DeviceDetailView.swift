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
                        offsets.forEach { context.delete(entries[$0]) }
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
            Text(relativeDate(entry.date))
                .font(.caption2.bold())
                .foregroundStyle(.cyan)
        }
        .padding(.vertical, 4)
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
