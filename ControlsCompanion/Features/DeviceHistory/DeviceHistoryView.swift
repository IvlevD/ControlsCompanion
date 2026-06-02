import SwiftUI

struct DeviceHistoryView: View {
    @State private var path = NavigationPath()
    @State private var searchText = ""
    @State private var showingAddUnit = false
    private let ckm = CloudKitManager.shared

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if ckm.teamCode.isEmpty {
                    noTeamView
                } else if ckm.isLoading && ckm.units.isEmpty {
                    ProgressView("Loading…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchText.isEmpty {
                    unitsList
                } else {
                    searchResultsList
                }
            }
            .navigationTitle("Jobs Browser")
            .searchable(text: $searchText, prompt: "Search notes, devices…")
            .toolbar {
                if !ckm.teamCode.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showingAddUnit = true } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .navigationDestination(for: CCPlantUnit.self) { unit in
                UnitDevicesView(unit: unit)
            }
            .navigationDestination(for: CCPlantDevice.self) { device in
                DeviceDetailView(device: device)
            }
            .task {
                guard !ckm.teamCode.isEmpty, ckm.units.isEmpty else { return }
                await ckm.loadJobsData(teamCode: ckm.teamCode)
            }
            .refreshable {
                await ckm.loadTeamData(code: ckm.teamCode)
            }
            .sheet(isPresented: $showingAddUnit) {
                UnitEditorView()
            }
        }
    }

    private var unitsList: some View {
        Group {
            if ckm.units.isEmpty {
                ContentUnavailableView(
                    "No Units",
                    systemImage: "building.2",
                    description: Text("Tap + to add a plant unit.")
                )
            } else {
                List {
                    ForEach(ckm.units) { unit in
                        NavigationLink(value: unit) {
                            UnitRow(unit: unit)
                        }
                    }
                    .onDelete { offsets in
                        let toDelete = offsets.map { ckm.units[$0] }
                        Task { for unit in toDelete { await ckm.deleteUnit(unit) } }
                    }
                }
            }
        }
    }

    private var searchResultsList: some View {
        let q = searchText.lowercased()
        let matched = ckm.jobNotes.filter {
            $0.title.lowercased().contains(q) ||
            $0.note.lowercased().contains(q) ||
            $0.authorName.lowercased().contains(q)
        }
        return Group {
            if matched.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                List(matched) { note in
                    SearchResultRow(note: note)
                }
            }
        }
    }

    private var noTeamView: some View {
        ContentUnavailableView(
            "Team Required",
            systemImage: "person.3",
            description: Text("Jobs Browser is shared with your team. Join or create a team to get started.")
        )
    }
}

// MARK: - Unit Row

private struct UnitRow: View {
    let unit: CCPlantUnit
    private let ckm = CloudKitManager.shared

    private var deviceCount: Int {
        ckm.devices.filter { $0.unitID == unit.id }.count
    }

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
            VStack(alignment: .leading, spacing: 2) {
                Text(unit.name)
                    .font(.subheadline.bold())
                Text("\(deviceCount) \(deviceCount == 1 ? "device" : "devices")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Search Result Row

private struct SearchResultRow: View {
    let note: CCJobNote
    private let ckm = CloudKitManager.shared

    private var deviceName: String {
        ckm.devices.first(where: { $0.id == note.deviceID })?.name ?? "Unknown Device"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(deviceName)
                .font(.caption.bold())
                .foregroundStyle(.cyan)
            Text(note.title)
                .font(.subheadline.bold())
            if !note.note.isEmpty {
                Text(note.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            HStack {
                Text(note.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                if !note.authorName.isEmpty {
                    Text("· by \(note.authorName)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Unit Editor

struct UnitEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    private let ckm = CloudKitManager.shared

    var body: some View {
        NavigationStack {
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
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        Task {
                            await ckm.createUnit(name: trimmed)
                            dismiss()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
