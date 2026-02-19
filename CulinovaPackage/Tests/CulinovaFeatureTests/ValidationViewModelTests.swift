#if os(iOS)
import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct ValidationViewModelTests {
    let context: NSManagedObjectContext
    let items: [ScannedItem]

    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
        items = [
            ScannedItem(name: "Milk", quantity: 1, unit: "gallon", category: "Dairy"),
            ScannedItem(name: "Eggs", quantity: 12, unit: "count", category: "Dairy"),
            ScannedItem(name: "Bread", quantity: 1, unit: "count", category: "Pantry"),
        ]
    }

    @Test("Items are populated from input")
    @MainActor func itemsPopulated() {
        let vm = ValidationViewModel(items: items, context: context)
        #expect(vm.items.count == 3)
    }

    @Test("Remove item reduces count")
    @MainActor func removeItem() {
        let vm = ValidationViewModel(items: items, context: context)
        vm.removeItem(items[0])
        #expect(vm.items.count == 2)
        #expect(vm.items.first?.name == "Eggs")
    }

    @Test("Remove at offsets works")
    @MainActor func removeAtOffsets() {
        let vm = ValidationViewModel(items: items, context: context)
        vm.removeItem(at: IndexSet(integer: 1))
        #expect(vm.items.count == 2)
        #expect(vm.items[0].name == "Milk")
        #expect(vm.items[1].name == "Bread")
    }

    @Test("Update item changes fields")
    @MainActor func updateItem() {
        let vm = ValidationViewModel(items: items, context: context)
        let item = items[0]
        vm.updateItem(item, name: "Whole Milk", quantity: 2, unit: "gallon", category: "Dairy")

        #expect(vm.items[0].name == "Whole Milk")
        #expect(vm.items[0].quantity == 2)
    }

    @Test("Confirm all adds items to Core Data")
    @MainActor func confirmAll() throws {
        let vm = ValidationViewModel(items: items, context: context)
        let success = vm.confirmAll()
        #expect(success)

        let request = InventoryItem.sortedFetchRequest()
        let saved = try context.fetch(request)
        #expect(saved.count == 3)
    }

    @Test("Duplicate detection finds existing items")
    @MainActor func duplicateDetection() throws {
        // Add "Milk" to existing inventory
        InventoryItem.create(in: context, name: "Milk", quantity: 1, unit: "gallon", category: "Dairy")
        try context.save()

        let vm = ValidationViewModel(items: items, context: context)
        #expect(vm.isDuplicate(items[0]) == true)  // Milk is duplicate
        #expect(vm.isDuplicate(items[1]) == false)  // Eggs is not
    }
}
#endif
