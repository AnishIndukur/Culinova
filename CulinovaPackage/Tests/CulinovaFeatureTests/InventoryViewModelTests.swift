import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct InventoryViewModelTests {
    let context: NSManagedObjectContext
    let viewModel: InventoryViewModel

    @MainActor
    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
        viewModel = InventoryViewModel(context: context)
    }

    @Test("Load items populates list")
    @MainActor func loadItems() throws {
        InventoryItem.create(in: context, name: "Milk", quantity: 1, unit: "gallon", category: "Dairy")
        InventoryItem.create(in: context, name: "Bread", quantity: 1, unit: "count", category: "Pantry")
        try context.save()

        viewModel.loadItems()
        #expect(viewModel.items.count == 2)
    }

    @Test("Add item appears in list")
    @MainActor func addItem() {
        viewModel.addItem(name: "Eggs", quantity: 12, unit: "count", category: "Dairy")
        #expect(viewModel.items.count == 1)
        #expect(viewModel.items.first?.name == "Eggs")
    }

    @Test("Add item with expiry and storage")
    @MainActor func addItemWithExpiry() {
        let expiry = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        viewModel.addItem(name: "Chicken", quantity: 1, unit: "lb", category: "Meat", storageLocation: "Fridge", expiryDate: expiry)
        #expect(viewModel.items.count == 1)
        #expect(viewModel.items.first?.storageLocation == "Fridge")
        #expect(viewModel.items.first?.expiryDate != nil)
    }

    @Test("Delete item removes from list")
    @MainActor func deleteItem() {
        viewModel.addItem(name: "Butter", quantity: 1, unit: "count", category: "Dairy")
        let item = viewModel.items.first!
        viewModel.deleteItem(item)
        #expect(viewModel.items.isEmpty)
    }

    @Test("Update item changes fields")
    @MainActor func updateItem() {
        viewModel.addItem(name: "Butter", quantity: 1, unit: "count", category: "Dairy")
        let item = viewModel.items.first!
        let expiry = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
        viewModel.updateItem(item, name: "Unsalted Butter", quantity: 2, unit: "lb", category: "Dairy", storageLocation: "Fridge", expiryDate: expiry)

        #expect(viewModel.items.first?.name == "Unsalted Butter")
        #expect(viewModel.items.first?.quantity == 2)
        #expect(viewModel.items.first?.unit == "lb")
    }

    @Test("Search text filters items")
    @MainActor func searchFilters() {
        viewModel.addItem(name: "Chicken Breast", quantity: 500, unit: "g", category: "Meat")
        viewModel.addItem(name: "Rice", quantity: 1, unit: "lb", category: "Pantry")

        viewModel.searchText = "chicken"
        #expect(viewModel.filteredItems.count == 1)
        #expect(viewModel.filteredItems.first?.name == "Chicken Breast")
    }

    @Test("Empty search shows all items")
    @MainActor func emptySearchShowsAll() {
        viewModel.addItem(name: "Apple", quantity: 3, unit: "count", category: "Produce")
        viewModel.addItem(name: "Orange", quantity: 2, unit: "count", category: "Produce")

        viewModel.searchText = ""
        #expect(viewModel.filteredItems.count == 2)
    }

    @Test("Expiring soon filters correctly")
    @MainActor func expiringSoon() {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: Date())!

        viewModel.addItem(name: "Chicken", quantity: 1, unit: "lb", category: "Meat", storageLocation: "Fridge", expiryDate: tomorrow)
        viewModel.addItem(name: "Rice", quantity: 1, unit: "lb", category: "Pantry", storageLocation: "Pantry", expiryDate: nextWeek)

        #expect(viewModel.expiringSoonItems.count == 1)
        #expect(viewModel.expiringSoonItems.first?.name == "Chicken")
        #expect(viewModel.okItems.count == 1)
        #expect(viewModel.okItems.first?.name == "Rice")
    }

    @Test("Items sorted by expiry date soonest first")
    @MainActor func sortedByExpiry() {
        let day3 = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let day1 = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let day10 = Calendar.current.date(byAdding: .day, value: 10, to: Date())!

        viewModel.addItem(name: "Rice", quantity: 1, unit: "lb", category: "Pantry", storageLocation: "Pantry", expiryDate: day10)
        viewModel.addItem(name: "Chicken", quantity: 1, unit: "lb", category: "Meat", storageLocation: "Fridge", expiryDate: day1)
        viewModel.addItem(name: "Milk", quantity: 1, unit: "gallon", category: "Dairy", storageLocation: "Fridge", expiryDate: day3)

        let sorted = viewModel.filteredItems
        #expect(sorted[0].name == "Chicken")
        #expect(sorted[1].name == "Milk")
        #expect(sorted[2].name == "Rice")
    }
}
