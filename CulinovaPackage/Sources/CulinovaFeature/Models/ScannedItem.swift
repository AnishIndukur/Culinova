import Foundation

public struct ScannedItem: Identifiable, Sendable, Hashable {
    public let id: UUID
    public var name: String
    public var quantity: Double
    public var unit: String
    public var category: String
    public var estimatedShelfLifeDays: Int?
    public var suggestedStorage: String?

    public init(
        id: UUID = UUID(),
        name: String,
        quantity: Double = 1.0,
        unit: String = "count",
        category: String = "Other",
        estimatedShelfLifeDays: Int? = nil,
        suggestedStorage: String? = nil
    ) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
        self.estimatedShelfLifeDays = estimatedShelfLifeDays
        self.suggestedStorage = suggestedStorage
    }
}
