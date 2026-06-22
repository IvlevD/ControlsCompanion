import CoreData

@objc(SavedPrint)
public class SavedPrint: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var title: String
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var ocrResultsData: Data?
    @NSManaged public var strokesData: Data?
    @NSManaged public var thumbnailData: Data?
}

extension SavedPrint: Identifiable {}

extension SavedPrint {
    static func fetchAll() -> NSFetchRequest<SavedPrint> {
        let request = NSFetchRequest<SavedPrint>(entityName: "SavedPrint")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \SavedPrint.updatedAt, ascending: false)]
        return request
    }
}
