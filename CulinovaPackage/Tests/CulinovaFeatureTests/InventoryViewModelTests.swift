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
        viewModel.updateItem(item, name: "Unsalted Butter", quantity: 2, unit: "lb", category: "Dairy")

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

    @Test("Grouped by category returns sections")
    @MainActor func groupedByCategory() {
        viewModel.addItem(name: "Milk", quantity: 1, unit: "gallon", category: "Dairy")
        viewModel.addItem(name: "Chicken", quantity: 1, unit: "lb", category: "Meat")
        viewModel.addItem(name: "Butter", quantity: 1, unit: "count", category: "Dairy")

        let groups = viewModel.groupedByCategory
        #expect(groups.count == 2)

        let dairyGroup = groups.first { $0.0 == "Dairy" }
        #expect(dairyGroup?.1.count == 2)
    }
}
