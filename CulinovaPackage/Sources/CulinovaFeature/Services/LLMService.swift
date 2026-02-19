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

    @Guide(description: "Estimated shelf life in days for this specific item based on typical storage. Be precise: chicken breast=2, bananas=5, canned beans=730, milk=7, eggs=28, bread=5, ground beef=2, lettuce=5, apples=21, yogurt=14")
    var estimatedShelfLifeDays: Int

    @Guide(description: "Suggested storage location: Fridge, Freezer, Pantry, or Counter")
    var suggestedStorage: String
}

@Generable
struct ShelfLifeResponse {
    @Guide(description: "Estimated shelf life in days. Be specific to the exact item, not just the category. Examples: chicken breast=2, whole milk=7, canned tuna=730, fresh salmon=2, apples=21, bananas=5, bread=5, butter=30, yogurt=14, eggs=28, lettuce=5, carrots=21, ground beef=2")
    var days: Int

    @Guide(description: "Best storage location: Fridge, Freezer, Pantry, or Counter")
    var storage: String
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
            For each item, estimate the shelf life in days and suggest the best storage location.
            Be very specific with shelf life: chicken breast=2 days, milk=7 days, canned beans=730 days, bananas=5 days, eggs=28 days.
            """)
        self.receiptSession = session

        let prompt = "Extract grocery items from this receipt:\n\n\(ocrText)"

        let response = try await session.respond(to: prompt, generating: ScannedItemList.self)

        return response.content.items.map { item in
            ScannedItem(
                name: item.name,
                quantity: item.quantity,
                unit: item.unit,
                category: item.category,
                estimatedShelfLifeDays: item.estimatedShelfLifeDays,
                suggestedStorage: item.suggestedStorage
            )
        }
    }

    public func estimateShelfLife(itemName: String, category: String) async throws -> (days: Int, storage: String) {
        let session = LanguageModelSession(instructions: """
            You are a food shelf life expert. Estimate how many days a specific grocery item will last \
            and where it should be stored. Be very precise for the specific item, not just the category.
            Examples: chicken breast=2 days (Fridge), whole milk=7 days (Fridge), canned tuna=730 days (Pantry), \
            bananas=5 days (Counter), eggs=28 days (Fridge), bread=5 days (Counter), ground beef=2 days (Fridge), \
            apples=21 days (Fridge), butter=30 days (Fridge), lettuce=5 days (Fridge), rice=365 days (Pantry).
            """)

        let prompt = "Estimate the shelf life for: \(itemName) (category: \(category))"
        let response = try await session.respond(to: prompt, generating: ShelfLifeResponse.self)
        return (days: response.content.days, storage: response.content.storage)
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

    public func estimateShelfLife(itemName: String, category: String) async throws -> (days: Int, storage: String) {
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
