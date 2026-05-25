import SwiftUI
import CoreData

struct GlossaryDetailView: View {
    let term: GlossaryTerm
    @Environment(\.managedObjectContext) private var context
    @State private var isFavorited = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let abbr = term.abbreviation {
                    Text(abbr)
                        .font(.title2.bold())
                        .foregroundStyle(.secondary)
                }

                Text(term.definition)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)

                Divider()

                Label(term.category, systemImage: "tag")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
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
