import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct InventoryServiceTests {
    let context: NSManagedObjectContext
    let service: InventoryService

    @MainActor
    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
        service = InventoryService(context: context)
    }

    @Test("Add item creates and persists")
    @MainActor func addItem() throws {
        let item = try service.add(name: "Eggs", quantity: 12, unit: "count", category: "Dairy")
        #expect(item.name == "Eggs")
        #expect(item.quantity == 12)
        #expect(item.unit == "count")
        #expect(item.category == "Dairy")
    }

    @Test("Fetch all returns added items")
    @MainActor func fetchAll() throws {
        try service.add(name: "Milk", quantity: 1, unit: "gallon", category: "Dairy")
        try service.add(name: "Bread", quantity: 1, unit: "count", category: "Pantry")

        let items = try service.fetchAll()
        #expect(items.count == 2)
    }

    @Test("Update item changes fields")
    @MainActor func updateItem() throws {
        let item = try service.add(name: "Butter", quantity: 1, unit: "count", category: "Dairy")
        try service.update(item, name: "Unsalted Butter", quantity: 2, unit: "lb", category: "Dairy")

        let items = try service.fetchAll()
        let updated = try #require(items.first { $0.id == item.id })
        #expect(updated.name == "Unsalted Butter")
        #expect(updated.quantity == 2)
        #expect(updated.unit == "lb")
        #expect(updated.dateModified != nil)
    }

    @Test("Delete item removes it")
    @MainActor func deleteItem() throws {
        let item = try service.add(name: "Yogurt", quantity: 1, unit: "count", category: "Dairy")
        try service.delete(item)

        let items = try service.fetchAll()
        #expect(items.isEmpty)
    }

    @Test("Search by name filters results")
    @MainActor func searchByName() throws {
        try service.add(name: "Chicken Breast", quantity: 500, unit: "g", category: "Meat")
        try service.add(name: "Chicken Thighs", quantity: 400, unit: "g", category: "Meat")
        try service.add(name: "Rice", quantity: 1, unit: "lb", category: "Pantry")

        let results = try service.search(query: "chicken")
        #expect(results.count == 2)

        let all = try service.search(query: "")
        #expect(all.count == 3)
    }

    @Test("Add from scanned items bulk inserts")
    @MainActor func addFromScannedItems() throws {
        let scanned = [
            ScannedItem(name: "Apples", quantity: 6, unit: "count", category: "Produce"),
            ScannedItem(name: "Bananas", quantity: 1, unit: "bunch", category: "Produce"),
            ScannedItem(name: "Cheddar", quantity: 200, unit: "g", category: "Dairy"),
        ]
        try service.addFromScannedItems(scanned)

        let items = try service.fetchAll()
        #expect(items.count == 3)
    }
}
