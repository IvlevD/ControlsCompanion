import CoreData

final class PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init() {
        container = NSPersistentContainer(name: "ControlsCompanion", managedObjectModel: Self.model)
        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data failed to load: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    // MARK: - Programmatic model — no .xcdatamodeld file required

    static let model: NSManagedObjectModel = {
        let model = NSManagedObjectModel()

        let favoriteEntity = NSEntityDescription()
        favoriteEntity.name = "FavoriteItem"
        favoriteEntity.managedObjectClassName = "FavoriteItem"
        favoriteEntity.properties = [
            attr("sourceType", .stringAttributeType),
            attr("sourceID", .stringAttributeType),
            attr("title", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
        ]

        let noteEntity = NSEntityDescription()
        noteEntity.name = "Note"
        noteEntity.managedObjectClassName = "Note"
        noteEntity.properties = [
            attr("title", .stringAttributeType),
            attr("content", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType),
        ]

        let savedPrintEntity = NSEntityDescription()
        savedPrintEntity.name = "SavedPrint"
        savedPrintEntity.managedObjectClassName = "SavedPrint"
        savedPrintEntity.properties = [
            attr("id", .stringAttributeType),
            attr("title", .stringAttributeType),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType),
            attr("ocrResultsData", .binaryDataAttributeType),
            attr("strokesData", .binaryDataAttributeType),
            attr("thumbnailData", .binaryDataAttributeType),
        ]

        model.entities = [favoriteEntity, noteEntity, savedPrintEntity]
        return model
    }()

    private static func attr(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
        let a = NSAttributeDescription()
        a.name = name
        a.attributeType = type
        a.isOptional = true
        return a
    }
}
