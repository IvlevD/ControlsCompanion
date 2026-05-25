import CoreData

@objc(Note)
public class Note: NSManagedObject {
    @NSManaged public var title: String
    @NSManaged public var content: String
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
}

extension Note: Identifiable {
    public var id: NSManagedObjectID { objectID }
}

extension Note {
    static func fetchAll() -> NSFetchRequest<Note> {
        let request = NSFetchRequest<Note>(entityName: "Note")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.updatedAt, ascending: false)]
        return request
    }
}
