import CoreData

extension InventoryItem {
    @discardableResult
    public static func create(
        in context: NSManagedObjectContext,
        name: String,
        quantity: Double = 1.0,
        unit: String = "count",
        category: String = "Other"
    ) -> InventoryItem {
        let item = InventoryItem(context: context)
        item.id = UUID()
        item.name = name
        item.quantity = quantity
        item.unit = unit
        item.category = category
        item.dateAdded = Date()
        return item
    }

    public static func sortedFetchRequest(by key: String = "name", ascending: Bool = true) -> NSFetchRequest<InventoryItem> {
        let request = NSFetchRequest<InventoryItem>(entityName: "InventoryItem")
        request.sortDescriptors = [NSSortDescriptor(key: key, ascending: ascending)]
        return request
    }
}
