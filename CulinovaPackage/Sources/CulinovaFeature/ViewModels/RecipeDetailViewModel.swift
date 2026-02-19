import Foundation

@MainActor @Observable
public final class RecipeDetailViewModel {
    public let scoredRecipe: ScoredRecipe

    public var recipeName: String { scoredRecipe.recipe.name }
    public var cuisine: String { scoredRecipe.recipe.cuisine }
    public var mealType: String { scoredRecipe.recipe.mealType }
    public var servings: Int { Int(scoredRecipe.recipe.servings) }
    public var instructions: String { scoredRecipe.recipe.instructions }
    public var isGenerated: Bool { scoredRecipe.recipe.isGenerated }
    public var matchPercent: Double { scoredRecipe.matchPercent }
    public var imageName: String? { scoredRecipe.recipe.imageName }
    public var imageData: Data? { scoredRecipe.recipe.imageData }

    public var ingredients: [IngredientMatch] {
        let missingSet = Set(scoredRecipe.missingIngredients.map { $0.lowercased() })
        return scoredRecipe.recipe.ingredientArray.map { ingredient in
            let isMissing = missingSet.contains(ingredient.name.lowercased())
            return IngredientMatch(
                name: ingredient.name,
                quantity: ingredient.quantity,
                unit: ingredient.unit,
                isInInventory: !isMissing
            )
        }
    }

    public init(scoredRecipe: ScoredRecipe) {
        self.scoredRecipe = scoredRecipe
    }
}

public struct IngredientMatch: Identifiable {
    public let id = UUID()
    public let name: String
    public let quantity: Double
    public let unit: String
    public let isInInventory: Bool
}
