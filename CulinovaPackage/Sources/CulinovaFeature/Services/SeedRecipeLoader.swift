import CoreData
import Foundation

// MARK: - Codable types for JSON decoding

struct SeedRecipe: Codable {
    let name: String
    let cuisine: String
    let mealType: String
    let servings: Int
    let instructions: String
    let ingredients: [SeedIngredient]
}

struct SeedIngredient: Codable {
    let name: String
    let quantity: Double
    let unit: String
}

// MARK: - Loader

public enum SeedRecipeLoader {
    private static let seededKey = "recipesSeeded"

    @MainActor
    public static func seedIfNeeded(context: NSManagedObjectContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        guard let url = Bundle.module.url(forResource: "SeedRecipes", withExtension: "json") else {
            assertionFailure("SeedRecipes.json not found in bundle")
            return
        }

        let seeds: [SeedRecipe]
        do {
            let data = try Data(contentsOf: url)
            seeds = try JSONDecoder().decode([SeedRecipe].self, from: data)
        } catch {
            assertionFailure("Failed to decode SeedRecipes.json: \(error)")
            return
        }

        for seed in seeds {
            let recipe = Recipe.create(
                in: context,
                name: seed.name,
                cuisine: seed.cuisine,
                mealType: seed.mealType,
                instructions: seed.instructions,
                servings: Int16(seed.servings)
            )
            for ing in seed.ingredients {
                RecipeIngredient.create(
                    in: context,
                    name: ing.name,
                    quantity: ing.quantity,
                    unit: ing.unit,
                    recipe: recipe
                )
            }
        }

        do {
            try context.save()
            UserDefaults.standard.set(true, forKey: seededKey)
        } catch {
            context.rollback()
        }
    }

    /// Reset seed flag (for testing)
    public static func resetSeedFlag() {
        UserDefaults.standard.removeObject(forKey: seededKey)
    }
}
