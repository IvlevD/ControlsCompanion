import SwiftUI
import CoreData

struct GlossaryDetailView: View {
    let term: GlossaryTerm
    @Environment(\.managedObjectContext) private var context
    @State private var isFavorited = false

    private var catStyle: (icon: String, color: Color) { glossaryCategoryStyle(term.category) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Category badge
                HStack(spacing: 6) {
                    Image(systemName: catStyle.icon)
                        .font(.caption.bold())
                    Text(term.category)
                        .font(.caption.bold())
                }
                .foregroundStyle(catStyle.color)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(catStyle.color.opacity(0.1))
                .clipShape(Capsule())

                // Abbreviation (large, accented)
                if let abbr = term.abbreviation {
                    Text(abbr)
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(catStyle.color)
                }

                // Definition
                Text(term.definition)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.primary)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(term.term)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            Button { toggleFavorite() } label: {
                Image(systemName: isFavorited ? "star.fill" : "star")
                    .foregroundStyle(isFavorited ? .yellow : .primary)
            }
        }
        .onAppear {
            isFavorited = FavoriteItem.isFavorited(sourceID: term.id, context: context)
        }
    }

    private func toggleFavorite() {
        if isFavorited {
            let request = NSFetchRequest<FavoriteItem>(entityName: "FavoriteItem")
            request.predicate = NSPredicate(format: "sourceID == %@", term.id)
            request.fetchLimit = 1
            if let item = try? context.fetch(request).first {
                context.delete(item)
                try? context.save()
            }
        } else {
            let item = FavoriteItem(context: context)
            item.sourceType = "glossary"
            item.sourceID = term.id
            item.title = term.term
            item.createdAt = Date()
            try? context.save()
        }
        isFavorited.toggle()
    }
}
