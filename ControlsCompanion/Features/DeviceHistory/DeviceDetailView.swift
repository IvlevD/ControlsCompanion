import SwiftUI
import CloudKit

struct DeviceDetailView: View {
    let device: CCPlantDevice
    @State private var showingAddNote = false
    @State private var noteToEdit: CCJobNote?
    private let ckm = CloudKitManager.shared

    private var notes: [CCJobNote] {
        ckm.jobNotes
            .filter { $0.deviceID == device.id }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        Group {
            if notes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "clock.badge.plus",
                    description: Text("Tap + to log the first note for this device.")
                )
            } else {
                List {
                    ForEach(notes) { note in
                        HistoryEntryRow(note: note)
                            .contentShape(Rectangle())
                            .onTapGesture { noteToEdit = note }
                    }
                    .onDelete { offsets in
                        let toDelete = offsets.map { notes[$0] }
                        Task { for note in toDelete { await ckm.deleteJobNote(note) } }
                    }
                }
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddNote = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            HistoryEntryEditorView(deviceID: device.id, unitID: device.unitID)
        }
        .sheet(item: $noteToEdit) { note in
            HistoryEntryEditorView(deviceID: device.id, unitID: device.unitID, note: note)
        }
    }
}

// MARK: - History Entry Row

struct HistoryEntryRow: View {
    let note: CCJobNote
    @State private var photos: [UIImage] = []
    @State private var viewingPhotoItem: PhotoItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(note.title)
                    .font(.subheadline.bold())
                Spacer()
                Text(note.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !note.note.isEmpty {
                Text(note.note)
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
                                .onTapGesture { viewingPhotoItem = PhotoItem(image: photos[i]) }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            HStack(spacing: 8) {
                Text(relativeDate(note.date))
                    .font(.caption2.bold())
                    .foregroundStyle(.cyan)
                if !note.authorName.isEmpty {
                    Text("· by \(note.authorName)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .task(id: note.id) {
            photos = note.photoAssets.compactMap { asset in
                guard let url = asset.fileURL, let data = try? Data(contentsOf: url) else { return nil }
                return UIImage(data: data)
            }
        }
        .sheet(item: $viewingPhotoItem) { item in
            PhotoViewerSheet(image: item.image)
        }
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Photo Viewer

private struct PhotoItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

private struct PhotoViewerSheet: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
                .ignoresSafeArea()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}
