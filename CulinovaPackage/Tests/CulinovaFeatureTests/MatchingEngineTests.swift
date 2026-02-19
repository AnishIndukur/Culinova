import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct MatchingEngineTests {
    let context: NSManagedObjectContext

    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
    }

    @Test("Perfect match returns 100%")
    func perfectMatch() {
        let recipe = Recipe.create(in: context, name: "Toast", cuisine: "American", mealType: "Breakfast", instructions: "Toast bread.")
        RecipeIngredient.create(in: context, name: "bread", quantity: 2, unit: "slice", recipe: recipe)
        RecipeIngredient.create(in: context, name: "butter", quantity: 1, unit: "tbsp", recipe: recipe)

        let inv1 = InventoryItem.create(in: context, name: "bread")
        let inv2 = InventoryItem.create(in: context, name: "butter")

        let results = MatchingEngine.score(recipes: [recipe], against: [inv1, inv2])
        #expect(results.count == 1)
        #expect(results[0].matchPercent == 100.0)
        #expect(results[0].matchedCount == 2)
        #expect(results[0].missingIngredients.isEmpty)
    }

    @Test("No match returns 0%")
    func noMatch() {
        let recipe = Recipe.create(in: context, name: "Steak", cuisine: "American", mealType: "Dinner", instructions: "Grill steak.")
        RecipeIngredient.create(in: context, name: "steak", quantity: 1, unit: "lb", recipe: recipe)

        let inv = InventoryItem.create(in: context, name: "milk")

        let results = MatchingEngine.score(recipes: [recipe], against: [inv])
        #expect(results[0].matchPercent == 0.0)
        #expect(results[0].missingIngredients == ["steak"])
    }

    @Test("Partial match calculates correctly")
    func partialMatch() {
        let recipe = Recipe.create(in: context, name: "Pasta", cuisine: "Italian", mealType: "Dinner", instructions: "Cook pasta.")
        RecipeIngredient.create(in: context, name: "pasta", quantity: 1, unit: "lb", recipe: recipe)
        RecipeIngredient.create(in: context, name: "tomato sauce", quantity: 1, unit: "cup", recipe: recipe)
        RecipeIngredient.create(in: context, name: "garlic", quantity: 2, unit: "clove", recipe: recipe)
        RecipeIngredient.create(in: context, name: "basil", quantity: 1, unit: "tbsp", recipe: recipe)
        RecipeIngredient.create(in: context, name: "parmesan", quantity: 0.5, unit: "cup", recipe: recipe)

        let inv1 = InventoryItem.create(in: context, name: "pasta")
        let inv2 = InventoryItem.create(in: context, name: "garlic")
        let inv3 = InventoryItem.create(in: context, name: "basil")

        let results = MatchingEngine.score(recipes: [recipe], against: [inv1, inv2, inv3])
        #expect(results[0].matchPercent == 60.0)
        #expect(results[0].matchedCount == 3)
        #expect(results[0].totalCount == 5)
    }

    @Test("Contains matching works for partial names")
    func containsMatching() {
        let recipe = Recipe.create(in: context, name: "Chicken Salad", cuisine: "American", mealType: "Lunch", instructions: "Mix.")
        RecipeIngredient.create(in: context, name: "chicken", quantity: 1, unit: "lb", recipe: recipe)

        let inv = InventoryItem.create(in: context, name: "chicken breast")

        let results = MatchingEngine.score(recipes: [recipe], against: [inv])
        #expect(results[0].matchPercent == 100.0)
    }

    @Test("Quick trip identifies recipes within 3 missing")
    func quickTrip() {
        let recipe = Recipe.create(in: context, name: "Stir Fry", cuisine: "Chinese", mealType: "Dinner", instructions: "Stir fry.")
        RecipeIngredient.create(in: context, name: "rice", quantity: 1, unit: "cup", recipe: recipe)
        RecipeIngredient.create(in: context, name: "soy sauce", quantity: 2, unit: "tbsp", recipe: recipe)
        RecipeIngredient.create(in: context, name: "vegetables", quantity: 2, unit: "cup", recipe: recipe)
        RecipeIngredient.create(in: context, name: "oil", quantity: 1, unit: "tbsp", recipe: recipe)
        RecipeIngredient.create(in: context, name: "ginger", quantity: 1, unit: "tsp", recipe: recipe)

        let inv1 = InventoryItem.create(in: context, name: "rice")
        let inv2 = InventoryItem.create(in: context, name: "soy sauce")
        let inv3 = InventoryItem.create(in: context, name: "oil")

        let results = MatchingEngine.score(recipes: [recipe], against: [inv1, inv2, inv3])
        #expect(results[0].isQuickTrip == true)
        #expect(results[0].missingIngredients.count == 2)
    }

    @Test("Results sorted by match percent descending")
    func sortedByMatch() {
        let r1 = Recipe.create(in: context, name: "Recipe A", cuisine: "A", mealType: "Dinner", instructions: "A")
        RecipeIngredient.create(in: context, name: "apple", quantity: 1, unit: "count", recipe: r1)

        let r2 = Recipe.create(in: context, name: "Recipe B", cuisine: "B", mealType: "Dinner", instructions: "B")
        RecipeIngredient.create(in: context, name: "banana", quantity: 1, unit: "count", recipe: r2)

        let inv = InventoryItem.create(in: context, name: "banana")

        let results = MatchingEngine.score(recipes: [r1, r2], against: [inv])
        #expect(results[0].recipe.name == "Recipe B")
        #expect(results[1].recipe.name == "Recipe A")
    }

    @Test("Empty inventory returns 0% for all recipes")
    func emptyInventory() {
        let recipe = Recipe.create(in: context, name: "Any", cuisine: "Any", mealType: "Dinner", instructions: "Any")
        RecipeIngredient.create(in: context, name: "something", quantity: 1, unit: "count", recipe: recipe)

        let results = MatchingEngine.score(recipes: [recipe], against: [])
        #expect(results[0].matchPercent == 0.0)
    }

    @Test("Default pantry items count as matched even with empty inventory")
    func defaultPantryItems() {
        let recipe = Recipe.create(in: context, name: "Salted Eggs", cuisine: "American", mealType: "Breakfast", instructions: "Cook.")
        RecipeIngredient.create(in: context, name: "eggs", quantity: 2, unit: "count", recipe: recipe)
        RecipeIngredient.create(in: context, name: "salt", quantity: 1, unit: "tsp", recipe: recipe)
        RecipeIngredient.create(in: context, name: "butter", quantity: 1, unit: "tbsp", recipe: recipe)
        RecipeIngredient.create(in: context, name: "pepper", quantity: 1, unit: "tsp", recipe: recipe)

        // Only eggs in inventory — salt, butter, pepper are default pantry items
        let inv = InventoryItem.create(in: context, name: "eggs")
        let results = MatchingEngine.score(recipes: [recipe], against: [inv])
        #expect(results[0].matchPercent == 100.0)
        #expect(results[0].missingIngredients.isEmpty)
    }
}
