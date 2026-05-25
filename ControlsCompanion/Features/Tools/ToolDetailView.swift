import SwiftUI
import CoreData

struct ToolDetailView: View {
    let tool: CalibrationTool
    @Environment(\.managedObjectContext) private var context
    @State private var isFavorited = false

    private var color: Color { toolCategoryColor(tool.category) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // MARK: Hero Header
                heroHeader

                // MARK: Common Models
                if !tool.examples.isEmpty {
                    sectionHeader(title: "Common Models", icon: "tag")
                    modelChips
                }

                // MARK: Used For
                if !tool.usedFor.isEmpty {
                    sectionHeader(title: "Used For", icon: "checkmark.circle")
                    bulletList(items: tool.usedFor, bulletIcon: "checkmark", bulletColor: .green)
                }

                // MARK: Warnings
                if !tool.warnings.isEmpty {
                    alertCard(title: "Warnings", icon: "exclamationmark.triangle.fill",
                              color: .orange, items: tool.warnings)
                }

                // MARK: Do NOTs
                if !tool.doNots.isEmpty {
                    alertCard(title: "Do NOT", icon: "xmark.octagon.fill",
                              color: .red, items: tool.doNots)
                }

                // MARK: Tips
                if !tool.tips.isEmpty {
                    alertCard(title: "Tips", icon: "lightbulb.fill",
                              color: .blue, items: tool.tips)
                }
            }
            .padding(16)
        }
        .navigationTitle(tool.name)
        .navigationBarTitleDisplayMode(.inline)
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

    // MARK: - Subviews

    private var heroHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                Image(systemName: tool.categoryIcon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(tool.category)
                    .font(.caption.bold())
                    .foregroundStyle(color)
                Text(tool.name)
                    .font(.title3.bold())
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var modelChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tool.examples, id: \.self) { example in
                    Text(example)
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.secondary.opacity(0.2), lineWidth: 1))
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.horizontal, -16)
    }

    @ViewBuilder
    private func sectionHeader(title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.headline)
    }

    @ViewBuilder
    private func bulletList(items: [String], bulletIcon: String, bulletColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 10) {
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
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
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
        .background(color.opacity(0.09))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.22), lineWidth: 1))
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
