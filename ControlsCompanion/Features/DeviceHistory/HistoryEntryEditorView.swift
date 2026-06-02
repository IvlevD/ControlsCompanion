import SwiftUI
import PhotosUI
import CloudKit

struct HistoryEntryEditorView: View {
    let deviceID: String
    let unitID: String
    var note: CCJobNote?

    @Environment(\.dismiss) private var dismiss
    private let ckm = CloudKitManager.shared

    @State private var title = ""
    @State private var noteText = ""
    @State private var date = Date()
    @State private var photos: [UIImage] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isSaving = false

    private var isEditing: Bool { note != nil }

    init(deviceID: String, unitID: String, note: CCJobNote? = nil) {
        self.deviceID = deviceID
        self.unitID = unitID
        self.note = note
        if let note {
            _title = State(initialValue: note.title)
            _noteText = State(initialValue: note.note)
            _date = State(initialValue: note.date)
            _photos = State(initialValue: note.photoAssets.compactMap { asset in
                guard let url = asset.fileURL, let data = try? Data(contentsOf: url) else { return nil }
                return UIImage(data: data)
            })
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
                    TextEditor(text: $noteText)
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
                            Label("Add Photos", systemImage: "photo.badge.plus")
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
            .navigationTitle(isEditing ? "Edit Note" : "New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .overlay {
                if isSaving {
                    ProgressView("Saving…")
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private func save() {
        isSaving = true
        let t = title.trimmingCharacters(in: .whitespaces)
        let n = noteText.trimmingCharacters(in: .whitespaces)
        Task {
            if let existing = note {
                await ckm.updateJobNote(existing, title: t, note: n, date: date, photos: photos)
            } else {
                await ckm.createJobNote(title: t, note: n, date: date,
                                        deviceID: deviceID, unitID: unitID, photos: photos)
            }
            dismiss()
        }
    }
}
