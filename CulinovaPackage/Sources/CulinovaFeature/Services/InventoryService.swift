import CoreData

@MainActor
public final class InventoryService {
    private let context: NSManagedObjectContext

    public init(context: NSManagedObjectContext) {
        self.context = context
    }

    public func fetchAll() throws -> [InventoryItem] {
        let request = InventoryItem.sortedFetchRequest()
        return try context.fetch(request)
    }

    @discardableResult
    public func add(name: String, quantity: Double, unit: String, category: String) throws -> InventoryItem {
        let item = InventoryItem.create(in: context, name: name, quantity: quantity, unit: unit, category: category)
        try context.save()
        return item
    }

    public func update(_ item: InventoryItem, name: String, quantity: Double, unit: String, category: String) throws {
        item.name = name
        item.quantity = quantity
        item.unit = unit
        item.category = category
        item.dateModified = Date()
        try context.save()
    }

    public func delete(_ item: InventoryItem) throws {
        context.delete(item)
        try context.save()
    }

    public func search(query: String) throws -> [InventoryItem] {
        let request = InventoryItem.sortedFetchRequest()
        if !query.isEmpty {
            request.predicate = NSPredicate(format: "name CONTAINS[cd] %@", query)
        }
        return try context.fetch(request)
    }

    public func addFromScannedItems(_ scannedItems: [ScannedItem]) throws {
        for scanned in scannedItems {
            InventoryItem.create(
                in: context,
                name: scanned.name,
                quantity: scanned.quantity,
                unit: scanned.unit,
                category: scanned.category
            )
        }
        try context.save()
    }
}
