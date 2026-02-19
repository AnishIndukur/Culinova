import CoreData
import Foundation

public enum ExpiryStatus: Sendable {
    case expired
    case critical   // 0-2 days
    case warning    // 3-5 days
    case good       // 6-14 days
    case fresh      // 14+ days
    case unknown    // no expiry date set

    public var label: String {
        switch self {
        case .expired: return "Expired"
        case .critical: return "Expiring soon"
        case .warning: return "Use soon"
        case .good: return "Good"
        case .fresh: return "Fresh"
        case .unknown: return "No expiry"
        }
    }
}

extension InventoryItem {
    @discardableResult
    public static func create(
        in context: NSManagedObjectContext,
        name: String,
        quantity: Double = 1.0,
        unit: String = "count",
        category: String = "Other",
        storageLocation: String = "Fridge",
        expiryDate: Date? = nil
    ) -> InventoryItem {
        let item = InventoryItem(context: context)
        item.id = UUID()
        item.name = name
        item.quantity = quantity
        item.unit = unit
        item.category = category
        item.storageLocation = storageLocation
        item.expiryDate = expiryDate
        item.dateAdded = Date()
        return item
    }

    public static func sortedFetchRequest(by key: String = "name", ascending: Bool = true) -> NSFetchRequest<InventoryItem> {
        let request = NSFetchRequest<InventoryItem>(entityName: "InventoryItem")
        request.sortDescriptors = [NSSortDescriptor(key: key, ascending: ascending)]
        return request
    }

    public var daysUntilExpiry: Int? {
        guard let expiryDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: expiryDate)).day
    }

    public var expiryStatus: ExpiryStatus {
        guard let days = daysUntilExpiry else { return .unknown }
        if days < 0 { return .expired }
        if days <= 2 { return .critical }
        if days <= 5 { return .warning }
        if days <= 14 { return .good }
        return .fresh
    }

    public var expiryDisplayText: String? {
        guard let days = daysUntilExpiry else { return nil }
        if days < 0 { return "Expired \(abs(days))d ago" }
        if days == 0 { return "Expires today" }
        if days == 1 { return "In 1 day" }
        return "In \(days) days"
    }

    public var daysAgo: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: dateAdded), to: Calendar.current.startOfDay(for: Date())).day ?? 0
    }
}
