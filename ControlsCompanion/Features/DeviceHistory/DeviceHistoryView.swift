import SwiftUI
import CoreData

struct DeviceHistoryView: View {
    @Binding var triggerAddUnit: Bool
    @FetchRequest(fetchRequest: PlantUnit.fetchAll()) private var units
    @FetchRequest(fetchRequest: HistoryEntry.fetchAll()) private var allEntries
    @FetchRequest(fetchRequest: PlantDevice.fetchAll()) private var allDevices
    @Environment(\.managedObjectContext) private var context
    @State private var path = NavigationPath()
    @State private var searchText = ""

    private var isSearching: Bool { !searchText.isEmpty }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if isSearching {
                    searchResultsList
                } else {
                    unitsList
                }
            }
            .navigationTitle("Jobs Browser")
            .searchable(text: $searchText, prompt: "Search entries, devices…")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(value: DeviceHistoryDestination.addUnit) {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationDestination(for: PlantUnit.self) { unit in
                UnitDevicesView(unit: unit)
            }
            .navigationDestination(for: PlantDevice.self) { device in
                DeviceDetailView(device: device)
            }
            .navigationDestination(for: DeviceHistoryDestination.self) { dest in
                if dest == .addUnit {
                    UnitEditorView()
                }
            }
        }
        .onChange(of: triggerAddUnit) { _, triggered in
            guard triggered else { return }
            path = NavigationPath()
            path.append(DeviceHistoryDestination.addUnit)
            triggerAddUnit = false
        }
    }

    private var unitsList: some View {
        Group {
            if units.isEmpty {
                ContentUnavailableView(
                    "No Units",
                    systemImage: "building.2",
                    description: Text("Tap + to add a plant unit.")
                )
            } else {
                List {
                    ForEach(units) { unit in
                        NavigationLink(value: unit) {
                            UnitRow(unit: unit)
                        }
                    }
                    .onDelete { offsets in
                        offsets.forEach { context.delete(units[$0]) }
                        try? context.save()
                    }
                }
            }
        }
    }

    private var searchResultsList: some View {
        let q = searchText.lowercased()
        let deviceNames: [String: String] = Dictionary(
            uniqueKeysWithValues: allDevices.map { ($0.id, $0.name.lowercased()) }
        )
        let matched = allEntries.filter {
            $0.title.lowercased().contains(q) ||
            $0.note.lowercased().contains(q) ||
            (deviceNames[$0.deviceID] ?? "").contains(q)
        }
        return Group {
            if matched.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                List(matched) { entry in
                    SearchResultRow(entry: entry)
                }
            }
        }
    }
}

// MARK: - Unit Row

private struct UnitRow: View {
    let unit: PlantUnit

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.cyan.opacity(0.14))
                    .frame(width: 40, height: 40)
                Image(systemName: "building.2.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.cyan)
            }
            Text(unit.name)
                .font(.subheadline.bold())
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Search Result Row

private struct SearchResultRow: View {
    let entry: HistoryEntry
    @FetchRequest private var devices: FetchedResults<PlantDevice>

    init(entry: HistoryEntry) {
        self.entry = entry
        _devices = FetchRequest(
            entity: PlantDevice.entity(),
            sortDescriptors: [],
            predicate: NSPredicate(format: "id == %@", entry.deviceID)
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let device = devices.first {
                Text(device.name)
                    .font(.caption.bold())
                    .foregroundStyle(.cyan)
            }
            Text(entry.title)
                .font(.subheadline.bold())
            Text(entry.note)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Navigation Destination

enum DeviceHistoryDestination: Hashable {
    case addUnit
}

// MARK: - Unit Editor

struct UnitEditorView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        Form {
            Section("Unit Name") {
                TextField("e.g. Unit 50", text: $name)
            }
        }
        .navigationTitle("New Unit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    let u = PlantUnit(context: context)
                    u.id = UUID().uuidString
                    u.name = name.trimmingCharacters(in: .whitespaces)
                    try? context.save()
                    dismiss()
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
        }
    }
}
