import SwiftUI
import CoreData

struct UnitDevicesView: View {
    let unit: PlantUnit
    @FetchRequest private var devices: FetchedResults<PlantDevice>
    @Environment(\.managedObjectContext) private var context
    @State private var showingAddDevice = false

    init(unit: PlantUnit) {
        self.unit = unit
        _devices = FetchRequest(fetchRequest: PlantDevice.fetchAll(unitID: unit.id))
    }

    var body: some View {
        Group {
            if devices.isEmpty {
                ContentUnavailableView(
                    "No Devices",
                    systemImage: "cpu",
                    description: Text("Tap + to add a device in \(unit.name).")
                )
            } else {
                List {
                    ForEach(devices) { device in
                        NavigationLink(value: device) {
                            DeviceRow(device: device)
                        }
                    }
                    .onDelete { offsets in
                        offsets.forEach { context.delete(devices[$0]) }
                        try? context.save()
                    }
                }
            }
        }
        .navigationTitle(unit.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddDevice = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddDevice) {
            DeviceEditorView(unitID: unit.id)
        }
    }
}

// MARK: - Device Row

private struct DeviceRow: View {
    let device: PlantDevice
    @FetchRequest private var entries: FetchedResults<HistoryEntry>

    init(device: PlantDevice) {
        self.device = device
        _entries = FetchRequest(fetchRequest: HistoryEntry.fetchAll(deviceID: device.id))
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: "memorychip")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.blue)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(device.name)
                    .font(.subheadline.bold())
                Text("\(entries.count) \(entries.count == 1 ? "entry" : "entries")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Device Editor

struct DeviceEditorView: View {
    let unitID: String
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Device Name") {
                    TextField("e.g. Feed Water Flow Transmitter", text: $name)
                }
            }
            .navigationTitle("New Device")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let d = PlantDevice(context: context)
                        d.id = UUID().uuidString
                        d.name = name.trimmingCharacters(in: .whitespaces)
                        d.unitID = unitID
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
}
