import CoreData

@objc(FavoriteItem)
public class FavoriteItem: NSManagedObject {
    @NSManaged public var sourceType: String  // "tool" | "glossary"
    @NSManaged public var sourceID: String
    @NSManaged public var title: String
    @NSManaged public var createdAt: Date
}

extension FavoriteItem: Identifiable {
    public var id: NSManagedObjectID { objectID }
}

extension FavoriteItem {
    static func fetchAll() -> NSFetchRequest<FavoriteItem> {
        let request = NSFetchRequest<FavoriteItem>(entityName: "FavoriteItem")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FavoriteItem.createdAt, ascending: false)]
        return request
    }

    static func isFavorited(sourceID: String, context: NSManagedObjectContext) -> Bool {
        let request = NSFetchRequest<FavoriteItem>(entityName: "FavoriteItem")
        request.predicate = NSPredicate(format: "sourceID == %@", sourceID)
        request.fetchLimit = 1
        return (try? context.count(for: request)) ?? 0 > 0
    }
}
