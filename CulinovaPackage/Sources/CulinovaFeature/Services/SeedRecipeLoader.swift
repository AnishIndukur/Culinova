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
    let imageName: String?
}

struct SeedIngredient: Codable {
    let name: String
    let quantity: Double
    let unit: String
}

// MARK: - Loader

public enum SeedRecipeLoader {
    private static let seededKey = "recipesSeeded_v2"

    @MainActor
    public static func seedIfNeeded(context: NSManagedObjectContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        // Delete old seed recipes before re-seeding with images
        let deleteRequest = NSFetchRequest<Recipe>(entityName: "Recipe")
        deleteRequest.predicate = NSPredicate(format: "isGenerated == NO")
        if let oldRecipes = try? context.fetch(deleteRequest) {
            for recipe in oldRecipes {
                context.delete(recipe)
            }
        }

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
                servings: Int16(seed.servings),
                imageName: seed.imageName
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
