import Foundation

#if os(iOS)
import FoundationModels

@Generable
struct GenerableScannedItem {
    @Guide(description: "The grocery item name, cleaned up and normalized (e.g., 'Organic Whole Milk' becomes 'whole milk')")
    var name: String

    @Guide(description: "The quantity purchased, default 1")
    var quantity: Double

    @Guide(description: "The unit of measurement: count, oz, lb, cup, gallon, g, ml")
    var unit: String

    @Guide(description: "The category: Dairy, Produce, Meat, Pantry, Frozen, Beverages, or Other")
    var category: String
}

@Generable
struct ScannedItemList {
    @Guide(description: "List of grocery items extracted from the receipt text")
    var items: [GenerableScannedItem]
}

@Generable
struct GenerableIngredient {
    @Guide(description: "Ingredient name")
    var name: String

    @Guide(description: "Quantity needed")
    var quantity: Double

    @Guide(description: "Unit of measurement")
    var unit: String
}

@Generable
struct GenerableRecipe {
    @Guide(description: "Recipe name")
    var name: String

    @Guide(description: "Cuisine type (e.g., Italian, Mexican, Chinese)")
    var cuisine: String

    @Guide(description: "Meal type: Breakfast, Lunch, Dinner, or Snack")
    var mealType: String

    @Guide(description: "Number of servings")
    var servings: Int

    @Guide(description: "Use only 4 to 8 ingredients per recipe. Do not use all available ingredients.")
    var ingredients: [GenerableIngredient]

    @Guide(description: "Each element is one cooking step as a plain sentence, without step numbers")
    var instructions: [String]
}

@Generable
struct GenerableRecipeList {
    @Guide(description: "Exactly 5 different recipe suggestions, each using a different subset of the available ingredients")
    var recipes: [GenerableRecipe]
}

public final class LLMService: LLMServiceProtocol, @unchecked Sendable {
    private var receiptSession: LanguageModelSession?
    private var recipeSession: LanguageModelSession?

    public init() {}

    public var isAvailable: Bool {
        get async {
            SystemLanguageModel.default.availability == .available
        }
    }

    public func parseReceipt(ocrText: String) async throws -> [ScannedItem] {
        let session = LanguageModelSession(instructions: """
            You are a grocery receipt parser. Extract individual grocery items from receipt text.
            Normalize item names: remove brand prefixes, size descriptors, and SKU numbers.
            Categorize each item into: Dairy, Produce, Meat, Pantry, Frozen, Beverages, or Other.
            If quantity is not clear, default to 1.
            If unit is not clear, default to "count".
            """)
        self.receiptSession = session

        let prompt = "Extract grocery items from this receipt:\n\n\(ocrText)"

        let response = try await session.respond(to: prompt, generating: ScannedItemList.self)

        return response.content.items.map { item in
            ScannedItem(
                name: item.name,
                quantity: item.quantity,
                unit: item.unit,
                category: item.category
            )
        }
    }

    public func generateRecipes(from ingredients: [String], cuisine: String?, mealType: String?) async throws -> [RecipeData] {
        var systemInstructions = """
            You are a creative home chef. Generate 5 different recipe ideas.

            IMPORTANT RULES:
            - Each recipe should use only 4 to 8 ingredients from the available list.
            - Do NOT try to use every ingredient. Pick a focused subset for each recipe.
            - Each recipe should use a DIFFERENT combination of ingredients.
            - Vary the cuisines and meal types across the 5 recipes.
            - Assume the cook has basic pantry staples (salt, pepper, oil, butter, sugar, flour, vinegar) already.
            - Keep recipes practical and achievable for a home cook.
            """
        if let cuisine {
            systemInstructions += "\nAll recipes should be \(cuisine) cuisine."
        }
        if let mealType {
            systemInstructions += "\nAll recipes should be suitable for \(mealType)."
        }

        let session = LanguageModelSession(instructions: systemInstructions)
        self.recipeSession = session

        let ingredientList = ingredients.joined(separator: ", ")
        let prompt = "Generate 5 different recipe ideas using a subset of these available ingredients: \(ingredientList)"

        let response = try await session.respond(to: prompt, generating: GenerableRecipeList.self)

        return response.content.recipes.map { recipe in
            RecipeData(
                name: recipe.name,
                cuisine: recipe.cuisine,
                mealType: recipe.mealType,
                instructions: recipe.instructions.joined(separator: "\n"),
                servings: recipe.servings,
                isGenerated: true,
                ingredients: recipe.ingredients.map { ing in
                    IngredientData(name: ing.name, quantity: ing.quantity, unit: ing.unit)
                }
            )
        }
    }
}
#else
// Fallback for platforms without FoundationModels (macOS tests, etc.)
public final class LLMService: LLMServiceProtocol, @unchecked Sendable {
    public init() {}

    public var isAvailable: Bool {
        get async { false }
    }

    public func parseReceipt(ocrText: String) async throws -> [ScannedItem] {
        throw LLMError.unavailable
    }

    public func generateRecipes(from ingredients: [String], cuisine: String?, mealType: String?) async throws -> [RecipeData] {
        throw LLMError.unavailable
    }
}
#endif

public enum LLMError: Error, LocalizedError {
    case unavailable
    case generationFailed

    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return "Apple Intelligence is not available on this device. Please enable it in Settings > Apple Intelligence & Siri."
        case .generationFailed:
            return "Failed to generate a response. Please try again."
        }
    }
}
