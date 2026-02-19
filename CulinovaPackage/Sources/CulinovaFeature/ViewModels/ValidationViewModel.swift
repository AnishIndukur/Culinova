#if os(iOS)
import CoreData
import SwiftUI

@MainActor @Observable
public final class ValidationViewModel {
    public var items: [ScannedItem]
    public var errorMessage: String?

    private let service: InventoryService
    private let existingNames: Set<String>

    public init(items: [ScannedItem], context: NSManagedObjectContext) {
        self.items = items
        self.service = InventoryService(context: context)

        // Load existing inventory names for duplicate detection
        let existing = (try? service.fetchAll()) ?? []
        self.existingNames = Set(existing.map { $0.name.lowercased().trimmingCharacters(in: .whitespaces) })
    }

    public func isDuplicate(_ item: ScannedItem) -> Bool {
        existingNames.contains(item.name.lowercased().trimmingCharacters(in: .whitespaces))
    }

    public func removeItem(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }

    public func removeItem(_ item: ScannedItem) {
        items.removeAll { $0.id == item.id }
    }

    public func updateItem(_ item: ScannedItem, name: String, quantity: Double, unit: String, category: String) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index] = ScannedItem(
            id: item.id,
            name: name,
            quantity: quantity,
            unit: unit,
            category: category
        )
    }

    public func confirmAll() -> Bool {
        do {
            try service.addFromScannedItems(items)
            return true
        } catch {
            errorMessage = "Failed to save items: \(error.localizedDescription)"
            return false
        }
    }
}
#endif
