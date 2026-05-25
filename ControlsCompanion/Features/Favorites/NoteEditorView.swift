import SwiftUI
import CoreData

struct NoteEditorView: View {
    var note: Note? = nil
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var noteContent = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Note title", text: $title)
                }
                Section("Content") {
                    TextEditor(text: $noteContent)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(note == nil ? "New Note" : "Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let note {
                    title = note.title
                    noteContent = note.content
                }
            }
        }
    }

    private func save() {
        let target = note ?? Note(context: context)
        let now = Date()
        target.title = title.trimmingCharacters(in: .whitespaces)
        target.content = noteContent
        if note == nil { target.createdAt = now }
        target.updatedAt = now
        try? context.save()
        dismiss()
    }
}
