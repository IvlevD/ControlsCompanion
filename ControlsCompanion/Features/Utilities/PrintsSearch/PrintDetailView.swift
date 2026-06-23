import SwiftUI
import CoreData

struct PrintDetailView: View {
    let print: SavedPrint
    @Environment(\.managedObjectContext) private var context

    @State private var image: UIImage?
    @State private var strokes: [MarkupStroke] = []
    @State private var ocrResults: [OCRTextResult] = []
    @State private var mode: CanvasMode = .navigate
    @State private var zoomRequest: NormalizedRect?
    @State private var searchText = ""
    @State private var isEditingTitle = false
    @State private var editedTitle = ""

    private var searchMatches: [OCRTextResult] {
        guard !searchText.isEmpty else { return [] }
        return ocrResults.filter { $0.text.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        ZStack(alignment: .top) {
            if let image {
                PrintCanvasView(
                    image: image,
                    strokes: $strokes,
                    mode: $mode,
                    zoomRequest: $zoomRequest,
                    onStrokesChanged: saveStrokes
                )
                .ignoresSafeArea(edges: .bottom)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            searchBar
        }
        .navigationTitle(print.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Rename") {
                    editedTitle = print.title
                    isEditingTitle = true
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            modeToolbar
        }
        .alert("Rename Print", isPresented: $isEditingTitle) {
            TextField("Title", text: $editedTitle)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                let trimmed = editedTitle.trimmingCharacters(in: .whitespaces)
                guard !trimmed.isEmpty else { return }
                print.title = trimmed
                print.updatedAt = Date()
                try? context.save()
            }
        }
        .task { load() }
    }

    // MARK: - Search

    private var searchBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search wire #, terminal, tag…", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 12)
            .padding(.top, 8)

            if !searchText.isEmpty {
                if searchMatches.isEmpty {
                    Text("No matches")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 6)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(searchMatches) { match in
                                Button {
                                    zoomRequest = match.boundingBox
                                    searchText = ""
                                } label: {
                                    HStack {
                                        Text(match.text)
                                            .font(.subheadline)
                                        Spacer()
                                        Image(systemName: "scope")
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                Divider()
                            }
                        }
                    }
                    .frame(maxHeight: 220)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                }
            }
        }
    }

    // MARK: - Mode Toolbar

    private var modeToolbar: some View {
        HStack(spacing: 0) {
            modeButton(icon: "hand.draw", label: "Navigate", isActive: mode == .navigate) {
                mode = .navigate
            }
            modeButton(icon: "highlighter", label: "Highlight", isActive: mode == .markup(.highlight)) {
                mode = .markup(.highlight)
            }
            modeButton(icon: "rectangle.dashed", label: "Mask", isActive: mode == .markup(.mask)) {
                mode = .markup(.mask)
            }
            modeButton(icon: "eraser", label: "Erase", isActive: mode == .erase) {
                mode = .erase
            }
        }
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func modeButton(icon: String, label: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(label)
                    .font(.system(size: 10))
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(isActive ? Color.indigo : Color.gray)
        }
    }

    // MARK: - Persistence

    private func load() {
        image = PrintImageStorage.load(printID: print.id)
        strokes = print.strokesData.flatMap { try? JSONDecoder().decode([MarkupStroke].self, from: $0) } ?? []
        ocrResults = print.ocrResultsData.flatMap { try? JSONDecoder().decode([OCRTextResult].self, from: $0) } ?? []
    }

    private func saveStrokes() {
        print.strokesData = try? JSONEncoder().encode(strokes)
        print.updatedAt = Date()
        try? context.save()
    }
}
