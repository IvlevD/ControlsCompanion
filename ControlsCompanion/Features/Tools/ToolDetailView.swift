import SwiftUI
import CoreData

struct ToolDetailView: View {
    let tool: CalibrationTool
    @Environment(\.managedObjectContext) private var context
    @State private var isFavorited = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Common Models
                if !tool.examples.isEmpty {
                    plainSection(title: "Common Models", icon: "tag") {
                        Text(tool.examples.joined(separator: "  ·  "))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                // Used For
                if !tool.usedFor.isEmpty {
                    plainSection(title: "Used For", icon: "checkmark.circle") {
                        bulletList(items: tool.usedFor, bulletIcon: "checkmark", bulletColor: .green)
                    }
                }

                // Warnings
                if !tool.warnings.isEmpty {
                    alertCard(title: "Warnings", icon: "exclamationmark.triangle.fill",
                              color: .orange, items: tool.warnings)
                }

                // Do NOTs
                if !tool.doNots.isEmpty {
                    alertCard(title: "Do NOT", icon: "xmark.octagon.fill",
                              color: .red, items: tool.doNots)
                }

                // Tips
                if !tool.tips.isEmpty {
                    alertCard(title: "Tips", icon: "lightbulb.fill",
                              color: .blue, items: tool.tips)
                }
            }
            .padding()
        }
        .navigationTitle(tool.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            Button { toggleFavorite() } label: {
                Image(systemName: isFavorited ? "star.fill" : "star")
                    .foregroundStyle(isFavorited ? .yellow : .primary)
            }
        }
        .onAppear {
            isFavorited = FavoriteItem.isFavorited(sourceID: tool.id, context: context)
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func plainSection<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon).font(.headline)
            content()
        }
    }

    @ViewBuilder
    private func bulletList(items: [String], bulletIcon: String, bulletColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: bulletIcon)
                        .foregroundStyle(bulletColor)
                        .font(.caption.bold())
                        .padding(.top, 3)
                    Text(item).font(.subheadline)
                }
            }
        }
    }

    @ViewBuilder
    private func alertCard(title: String, icon: String, color: Color, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: icon)
                            .foregroundStyle(color)
                            .font(.caption)
                            .padding(.top, 3)
                        Text(item).font(.subheadline)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.25), lineWidth: 1))
    }

    // MARK: - Favorite

    private func toggleFavorite() {
        if isFavorited {
            let request = NSFetchRequest<FavoriteItem>(entityName: "FavoriteItem")
            request.predicate = NSPredicate(format: "sourceID == %@", tool.id)
            request.fetchLimit = 1
            if let item = try? context.fetch(request).first {
                context.delete(item)
                try? context.save()
            }
        } else {
            let item = FavoriteItem(context: context)
            item.sourceType = "tool"
            item.sourceID = tool.id
            item.title = tool.name
            item.createdAt = Date()
            try? context.save()
        }
        isFavorited.toggle()
    }
}
