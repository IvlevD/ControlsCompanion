import SwiftUI

struct UnitDevicesView: View {
    let unit: CCPlantUnit
    @State private var showingAddDevice = false
    private let ckm = CloudKitManager.shared

    private var devices: [CCPlantDevice] {
        ckm.devices.filter { $0.unitID == unit.id }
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
                        let toDelete = offsets.map { devices[$0] }
                        Task { for device in toDelete { await ckm.deleteDevice(device) } }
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
    let device: CCPlantDevice
    private let ckm = CloudKitManager.shared

    private var noteCount: Int {
        ckm.jobNotes.filter { $0.deviceID == device.id }.count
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
                Text("\(noteCount) \(noteCount == 1 ? "note" : "notes")")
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
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    private let ckm = CloudKitManager.shared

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
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        Task {
                            await ckm.createDevice(name: trimmed, unitID: unitID)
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
