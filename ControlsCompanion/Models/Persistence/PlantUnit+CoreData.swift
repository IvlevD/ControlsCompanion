import CoreData

@objc(PlantUnit)
public class PlantUnit: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var name: String
}

extension PlantUnit: Identifiable {}

extension PlantUnit {
    static func fetchAll() -> NSFetchRequest<PlantUnit> {
        let request = NSFetchRequest<PlantUnit>(entityName: "PlantUnit")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \PlantUnit.name, ascending: true)]
        return request
    }
}
