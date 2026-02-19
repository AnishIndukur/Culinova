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
        let base = searchText.isEmpty ? items : items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        // Sort by expiry date (soonest first), items without expiry at the end
        return base.sorted { a, b in
            switch (a.expiryDate, b.expiryDate) {
            case let (dateA?, dateB?): return dateA < dateB
            case (_?, nil): return true
            case (nil, _?): return false
            case (nil, nil): return a.name < b.name
            }
        }
    }

    public var expiringSoonItems: [InventoryItem] {
        filteredItems.filter { item in
            guard let days = item.daysUntilExpiry else { return false }
            return days <= 3 && days >= 0
        }
    }

    public var expiredItems: [InventoryItem] {
        filteredItems.filter { item in
            guard let days = item.daysUntilExpiry else { return false }
            return days < 0
        }
    }

    public var okItems: [InventoryItem] {
        filteredItems.filter { item in
            guard let days = item.daysUntilExpiry else { return true }
            return days > 3
        }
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

    public func addItem(
        name: String,
        quantity: Double,
        unit: String,
        category: String,
        storageLocation: String = "Fridge",
        expiryDate: Date? = nil
    ) {
        do {
            try service.add(
                name: name,
                quantity: quantity,
                unit: unit,
                category: category,
                storageLocation: storageLocation,
                expiryDate: expiryDate
            )
            loadItems()
        } catch {
            errorMessage = "Failed to add item: \(error.localizedDescription)"
        }
    }

    public func updateItem(
        _ item: InventoryItem,
        name: String,
        quantity: Double,
        unit: String,
        category: String,
        storageLocation: String,
        expiryDate: Date?
    ) {
        do {
            try service.update(item, name: name, quantity: quantity, unit: unit, category: category, storageLocation: storageLocation, expiryDate: expiryDate)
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
