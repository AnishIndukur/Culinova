import CoreData

public struct ScoredRecipe {
    public let recipe: Recipe
    public let matchPercent: Double
    public let matchedCount: Int
    public let totalCount: Int
    public let missingIngredients: [String]
    public let isQuickTrip: Bool
}

public struct MatchingEngine {
    public static func score(recipes: [Recipe], against inventory: [InventoryItem]) -> [ScoredRecipe] {
        let inventoryNames = Set(inventory.map { $0.name.lowercased().trimmingCharacters(in: .whitespaces) })

        return recipes.map { recipe in
            let ingredients = recipe.ingredientArray
            let total = ingredients.count
            guard total > 0 else {
                return ScoredRecipe(
                    recipe: recipe,
                    matchPercent: 0,
                    matchedCount: 0,
                    totalCount: 0,
                    missingIngredients: [],
                    isQuickTrip: false
                )
            }

            var matched = 0
            var missing: [String] = []

            for ingredient in ingredients {
                let ingredientName = ingredient.name.lowercased().trimmingCharacters(in: .whitespaces)
                let isMatch = inventoryNames.contains(where: { inventoryName in
                    inventoryName.contains(ingredientName) || ingredientName.contains(inventoryName)
                })
                if isMatch {
                    matched += 1
                } else {
                    missing.append(ingredient.name)
                }
            }

            let percent = (Double(matched) / Double(total)) * 100.0
            let quickTrip = missing.count <= 3 && missing.count > 0

            return ScoredRecipe(
                recipe: recipe,
                matchPercent: percent,
                matchedCount: matched,
                totalCount: total,
                missingIngredients: missing,
                isQuickTrip: quickTrip
            )
        }
        .sorted { $0.matchPercent > $1.matchPercent }
    }
}
