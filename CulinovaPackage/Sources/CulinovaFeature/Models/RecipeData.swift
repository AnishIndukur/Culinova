import Foundation

public struct RecipeData: Sendable {
    public var name: String
    public var cuisine: String
    public var mealType: String
    public var instructions: String
    public var servings: Int
    public var isGenerated: Bool
    public var ingredients: [IngredientData]

    public init(
        name: String,
        cuisine: String,
        mealType: String,
        instructions: String,
        servings: Int = 4,
        isGenerated: Bool = false,
        ingredients: [IngredientData] = []
    ) {
        self.name = name
        self.cuisine = cuisine
        self.mealType = mealType
        self.instructions = instructions
        self.servings = servings
        self.isGenerated = isGenerated
        self.ingredients = ingredients
    }
}

public struct IngredientData: Sendable {
    public var name: String
    public var quantity: Double
    public var unit: String

    public init(name: String, quantity: Double, unit: String) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
    }
}
