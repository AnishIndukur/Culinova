import CoreData
import SwiftUI

@MainActor @Observable
public final class InventoryViewModel {
    public var items: [InventoryItem] = []
    public var searchText: String = ""
    public var showAddSheet = false
    public var editingItem: InventoryItem?
    public var errorMessage: String?

    private let service: InventoryService

    public init(context: NSManagedObjectContext) {
        self.service = InventoryService(context: context)
    }

    public var filteredItems: [InventoryItem] {
        if searchText.isEmpty {
            return items
        }
        return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    public var groupedByCategory: [(String, [InventoryItem])] {
        let grouped = Dictionary(grouping: filteredItems) { $0.category }
        return grouped.sorted { $0.key < $1.key }
    }

    public func loadItems() {
        do {
            items = try service.fetchAll()
        } catch {
            errorMessage = "Failed to load items: \(error.localizedDescription)"
        }
    }

    public func addItem(name: String, quantity: Double, unit: String, category: String) {
        do {
            try service.add(name: name, quantity: quantity, unit: unit, category: category)
            loadItems()
        } catch {
            errorMessage = "Failed to add item: \(error.localizedDescription)"
        }
    }

    public func updateItem(_ item: InventoryItem, name: String, quantity: Double, unit: String, category: String) {
        do {
            try service.update(item, name: name, quantity: quantity, unit: unit, category: category)
            loadItems()
        } catch {
            errorMessage = "Failed to update item: \(error.localizedDescription)"
        }
    }

    public func deleteItem(_ item: InventoryItem) {
        do {
            try service.delete(item)
            loadItems()
        } catch {
            errorMessage = "Failed to delete item: \(error.localizedDescription)"
        }
    }

    public func deleteItems(at offsets: IndexSet, in section: [InventoryItem]) {
        for index in offsets {
            deleteItem(section[index])
        }
    }
}
