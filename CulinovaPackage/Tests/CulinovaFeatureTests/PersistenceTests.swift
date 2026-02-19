import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct PersistenceTests {
    let context: NSManagedObjectContext

    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
    }

    @Test("Create and fetch inventory item")
    func createInventoryItem() throws {
        let item = InventoryItem.create(
            in: context,
            name: "Milk",
            quantity: 2.0,
            unit: "gallon",
            category: "Dairy"
        )
        try context.save()

        let request = InventoryItem.sortedFetchRequest()
        let items = try context.fetch(request)

        #expect(items.count == 1)
        #expect(items.first?.name == "Milk")
        #expect(items.first?.quantity == 2.0)
        #expect(items.first?.unit == "gallon")
        #expect(items.first?.category == "Dairy")
        #expect(items.first?.id == item.id)
    }

    @Test("Create recipe with ingredients")
    func createRecipeWithIngredients() throws {
        let recipe = Recipe.create(
            in: context,
            name: "Test Pasta",
            cuisine: "Italian",
            mealType: "Dinner",
            instructions: "Boil pasta. Add sauce.",
            servings: 2
        )
        RecipeIngredient.create(in: context, name: "pasta", quantity: 200, unit: "g", recipe: recipe)
        RecipeIngredient.create(in: context, name: "tomato sauce", quantity: 100, unit: "ml", recipe: recipe)
        try context.save()

        let request = Recipe.sortedFetchRequest()
        let recipes = try context.fetch(request)

        #expect(recipes.count == 1)
        let fetched = try #require(recipes.first)
        #expect(fetched.name == "Test Pasta")
        #expect(fetched.ingredientArray.count == 2)
        #expect(fetched.ingredientArray[0].name == "pasta")
        #expect(fetched.ingredientArray[1].name == "tomato sauce")
    }

    @Test("Cascade delete removes ingredients when recipe deleted")
    func deleteRecipeCascadesIngredients() throws {
        let recipe = Recipe.create(
            in: context,
            name: "Deletable",
            cuisine: "Test",
            mealType: "Test",
            instructions: "N/A"
        )
        RecipeIngredient.create(in: context, name: "item1", quantity: 1, unit: "count", recipe: recipe)
        RecipeIngredient.create(in: context, name: "item2", quantity: 1, unit: "count", recipe: recipe)
        try context.save()

        context.delete(recipe)
        try context.save()

        let ingredientRequest = NSFetchRequest<RecipeIngredient>(entityName: "RecipeIngredient")
        let remaining = try context.fetch(ingredientRequest)
        #expect(remaining.isEmpty)
    }

    @Test("Seed recipe loader populates recipes from JSON")
    @MainActor func seedRecipeLoader() throws {
        SeedRecipeLoader.resetSeedFlag()
        SeedRecipeLoader.seedIfNeeded(context: context)

        let request = Recipe.sortedFetchRequest()
        let recipes = try context.fetch(request)

        #expect(recipes.count >= 15)

        // Verify a known recipe
        let carbonara = recipes.first { $0.name == "Classic Spaghetti Carbonara" }
        let found = try #require(carbonara)
        #expect(found.cuisine == "Italian")
        #expect(found.mealType == "Dinner")
        #expect(found.ingredientArray.count == 5)

        // Verify idempotency — calling again shouldn't double recipes
        SeedRecipeLoader.seedIfNeeded(context: context)
        let recipesAfter = try context.fetch(request)
        #expect(recipesAfter.count == recipes.count)
    }
}
