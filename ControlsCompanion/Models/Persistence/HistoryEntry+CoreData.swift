import CoreData

@objc(HistoryEntry)
public class HistoryEntry: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var title: String
    @NSManaged public var note: String
    @NSManaged public var date: Date
    @NSManaged public var deviceID: String
}

extension HistoryEntry: Identifiable {}

extension HistoryEntry {
    static func fetchAll(deviceID: String) -> NSFetchRequest<HistoryEntry> {
        let request = NSFetchRequest<HistoryEntry>(entityName: "HistoryEntry")
        request.predicate = NSPredicate(format: "deviceID == %@", deviceID)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HistoryEntry.date, ascending: false)]
        return request
    }

    static func fetchAll() -> NSFetchRequest<HistoryEntry> {
        let request = NSFetchRequest<HistoryEntry>(entityName: "HistoryEntry")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HistoryEntry.date, ascending: false)]
        return request
    }
}
