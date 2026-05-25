import CoreData

@objc(PlantDevice)
public class PlantDevice: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var unitID: String
}

extension PlantDevice: Identifiable {}

extension PlantDevice {
    static func fetchAll(unitID: String) -> NSFetchRequest<PlantDevice> {
        let request = NSFetchRequest<PlantDevice>(entityName: "PlantDevice")
        request.predicate = NSPredicate(format: "unitID == %@", unitID)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \PlantDevice.name, ascending: true)]
        return request
    }

    static func fetchAll() -> NSFetchRequest<PlantDevice> {
        let request = NSFetchRequest<PlantDevice>(entityName: "PlantDevice")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \PlantDevice.name, ascending: true)]
        return request
    }
}
