import CoreData

@objc(InventoryItem)
public class InventoryItem: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var quantity: Double
    @NSManaged public var unit: String
    @NSManaged public var category: String
    @NSManaged public var dateAdded: Date
    @NSManaged public var dateModified: Date?
    @NSManaged public var expiryDate: Date?
    @NSManaged public var storageLocation: String
}
