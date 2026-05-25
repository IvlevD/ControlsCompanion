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

        let unitEntity = NSEntityDescription()
        unitEntity.name = "PlantUnit"
        unitEntity.managedObjectClassName = "PlantUnit"
        unitEntity.properties = [
            attr("id", .stringAttributeType),
            attr("name", .stringAttributeType),
        ]

        let deviceEntity = NSEntityDescription()
        deviceEntity.name = "PlantDevice"
        deviceEntity.managedObjectClassName = "PlantDevice"
        deviceEntity.properties = [
            attr("id", .stringAttributeType),
            attr("name", .stringAttributeType),
            attr("unitID", .stringAttributeType),
        ]

        let historyEntity = NSEntityDescription()
        historyEntity.name = "HistoryEntry"
        historyEntity.managedObjectClassName = "HistoryEntry"
        historyEntity.properties = [
            attr("id", .stringAttributeType),
            attr("title", .stringAttributeType),
            attr("note", .stringAttributeType),
            attr("date", .dateAttributeType),
            attr("deviceID", .stringAttributeType),
        ]

        model.entities = [favoriteEntity, noteEntity, unitEntity, deviceEntity, historyEntity]
        return model
    }()

    // MARK: - Seed

    func seedIfNeeded() {
        let key = "deviceHistorySeeded"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        let ctx = container.viewContext

        let unitNames = ["Unit 10", "Unit 20", "Unit 30", "Unit 40"]
        var unit30ID = ""
        for name in unitNames {
            let u = PlantUnit(context: ctx)
            u.id = UUID().uuidString
            u.name = name
            if name == "Unit 30" { unit30ID = u.id }
        }

        let device = PlantDevice(context: ctx)
        device.id = UUID().uuidString
        device.name = "Rosemount South Drum Pressure Transmitter"
        device.unitID = unit30ID

        let entry = HistoryEntry(context: ctx)
        entry.id = UUID().uuidString
        entry.title = "Calibration Completed"
        entry.note = "Zero reading off by 200 psi. Confirm correct range, calibration sheets had wrong information. Range not 0-600, actual 0-3000 psi."
        entry.date = Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date()
        entry.deviceID = device.id

        try? ctx.save()
        UserDefaults.standard.set(true, forKey: key)
    }

    private static func attr(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
        let a = NSAttributeDescription()
        a.name = name
        a.attributeType = type
        a.isOptional = true
        return a
    }
}
