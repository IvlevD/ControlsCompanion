import SwiftUI
import CoreData

struct HistoryEntryEditorView: View {
    let deviceID: String
    var entry: HistoryEntry?

    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var note = ""
    @State private var date = Date()

    private var isEditing: Bool { entry != nil }

    init(deviceID: String, entry: HistoryEntry? = nil) {
        self.deviceID = deviceID
        self.entry = entry
        if let entry {
            _title = State(initialValue: entry.title)
            _note = State(initialValue: entry.note)
            _date = State(initialValue: entry.date)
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
        let target = entry ?? HistoryEntry(context: context)
        if entry == nil {
            target.id = UUID().uuidString
            target.deviceID = deviceID
        }
        target.title = title.trimmingCharacters(in: .whitespaces)
        target.note = note.trimmingCharacters(in: .whitespaces)
        target.date = date
        try? context.save()
        dismiss()
    }
}
