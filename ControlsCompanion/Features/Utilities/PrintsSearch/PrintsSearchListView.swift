import SwiftUI
import CoreData

struct PrintsSearchListView: View {
    @FetchRequest(fetchRequest: SavedPrint.fetchAll()) private var prints
    @Environment(\.managedObjectContext) private var context
    @State private var showingCapture = false

    var body: some View {
        Group {
            if prints.isEmpty {
                ContentUnavailableView(
                    "No Saved Prints",
                    systemImage: "doc.text.magnifyingglass",
                    description: Text("Tap + to photograph a schematic print.")
                )
            } else {
                List {
                    ForEach(prints) { print in
                        NavigationLink(value: print) {
                            PrintRow(print: print)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            PrintImageStorage.delete(printID: prints[index].id)
                            context.delete(prints[index])
                        }
                        try? context.save()
                    }
                }
            }
        }
        .navigationTitle("Prints Search")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingCapture = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .navigationDestination(for: SavedPrint.self) { print in
            PrintDetailView(print: print)
        }
        .sheet(isPresented: $showingCapture) {
            PrintCaptureView()
        }
    }
}

private struct PrintRow: View {
    @ObservedObject var print: SavedPrint

    private var thumbnail: UIImage? {
        print.thumbnailData.flatMap(UIImage.init)
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.indigo.opacity(0.14))
                    .frame(width: 44, height: 44)
                if let thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: "doc.text.image")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.indigo)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(print.title)
                    .font(.subheadline.bold())
                Text(print.updatedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
