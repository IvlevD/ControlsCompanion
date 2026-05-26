import SwiftUI
import CoreData
import PhotosUI

struct HistoryEntryEditorView: View {
    let deviceID: String
    var entry: HistoryEntry?

    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var note = ""
    @State private var date = Date()
    @State private var photos: [UIImage] = []
    @State private var pickerItems: [PhotosPickerItem] = []

    private var isEditing: Bool { entry != nil }

    init(deviceID: String, entry: HistoryEntry? = nil) {
        self.deviceID = deviceID
        self.entry = entry
        if let entry {
            _title = State(initialValue: entry.title)
            _note = State(initialValue: entry.note)
            _date = State(initialValue: entry.date)
            _photos = State(initialValue: PhotoStorage.load(entryID: entry.id))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("e.g. Calibration Completed", text: $title)
                }

                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .labelsHidden()
                }

                Section("Notes") {
                    TextEditor(text: $note)
                        .frame(minHeight: 120)
                }

                Section {
                    if !photos.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(photos.indices, id: \.self) { i in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: photos[i])
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 90, height: 90)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                        Button {
                                            photos.remove(at: i)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundStyle(.white, .black.opacity(0.7))
                                        }
                                        .offset(x: 5, y: -5)
                                    }
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }

                    if photos.count < 3 {
                        PhotosPicker(
                            selection: $pickerItems,
                            maxSelectionCount: 3 - photos.count,
                            matching: .images
                        ) {
                            Label("Add Photo\(photos.count == 2 ? "" : "s")", systemImage: "photo.badge.plus")
                        }
                        .onChange(of: pickerItems) {
                            guard !pickerItems.isEmpty else { return }
                            Task {
                                for item in pickerItems {
                                    if let data = try? await item.loadTransferable(type: Data.self),
                                       let img = UIImage(data: data),
                                       photos.count < 3 {
                                        photos.append(img)
                                    }
                                }
                                pickerItems = []
                            }
                        }
                    }
                } header: {
                    Text("Photos (\(photos.count)/3)")
                }
            }
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func save() {
        let isNew = entry == nil
        let target = entry ?? HistoryEntry(context: context)
        if isNew {
            target.id = UUID().uuidString
            target.deviceID = deviceID
        }
        target.title = title.trimmingCharacters(in: .whitespaces)
        target.note = note.trimmingCharacters(in: .whitespaces)
        target.date = date
        try? context.save()
        PhotoStorage.save(photos, entryID: target.id)

        if isNew, let displayName = UserDefaults.standard.string(forKey: "CC_DisplayName") {
            AttributionStore.record(entryID: target.id, name: displayName)
            if CloudKitManager.shared.team != nil {
                let entryTitle = target.title
                let entryID = target.id
                Task {
                    await CloudKitManager.shared.publishActivity(
                        entryID: entryID,
                        entryTitle: entryTitle,
                        deviceName: ""
                    )
                }
            }
        }
        dismiss()
    }
}
