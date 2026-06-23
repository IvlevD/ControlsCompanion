import SwiftUI
import CoreData

struct PrintDetailView: View {
    let print: SavedPrint
    @Environment(\.managedObjectContext) private var context

    @State private var image: UIImage?
    @State private var strokes: [MarkupStroke] = []
    @State private var ocrResults: [OCRTextResult] = []
    @State private var mode: CanvasMode = .navigate
    @State private var highlightColor: HighlightColor = .yellow
    @State private var showingColorPicker = false
    @State private var zoomRequest: NormalizedRect?
    @State private var searchText = ""
    @State private var isEditingTitle = false
    @State private var editedTitle = ""
    @State private var shareImage: UIImage?
    @State private var showingShareSheet = false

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
                    highlightColor: highlightColor,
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
                Button {
                    share()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Rename") {
                    editedTitle = print.title
                    isEditingTitle = true
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            if let shareImage {
                ShareSheet(items: [shareImage])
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
            highlightModeButton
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

    /// Tap activates Highlight mode with the current color; hold reveals the
    /// pink/blue/green/yellow swatch picker.
    private var highlightModeButton: some View {
        let isActive = mode == .markup(.highlight)
        return Button {
            mode = .markup(.highlight)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "highlighter")
                    .font(.system(size: 18, weight: .semibold))
                Text("Highlight")
                    .font(.system(size: 10))
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(isActive ? Color(highlightColor.uiColor) : Color.gray)
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                showingColorPicker = true
            }
        )
        .popover(isPresented: $showingColorPicker, arrowEdge: .bottom) {
            colorPickerContent
        }
    }

    private var colorPickerContent: some View {
        HStack(spacing: 18) {
            ForEach(HighlightColor.allCases, id: \.self) { color in
                Button {
                    highlightColor = color
                    mode = .markup(.highlight)
                    showingColorPicker = false
                } label: {
                    Circle()
                        .fill(Color(color.uiColor))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Circle().strokeBorder(Color.primary, lineWidth: highlightColor == color ? 2 : 0)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .presentationCompactAdaptation(.popover)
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

    private func share() {
        guard let image else { return }
        shareImage = PrintExportRenderer.flatten(image: image, strokes: strokes)
        showingShareSheet = true
    }
}
