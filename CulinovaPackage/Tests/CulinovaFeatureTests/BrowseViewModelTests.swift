import Testing
import CoreData
@testable import CulinovaFeature

@Suite(.serialized)
struct BrowseViewModelTests {
    let context: NSManagedObjectContext

    init() {
        let controller = PersistenceController(inMemory: true)
        context = controller.container.viewContext
    }

    private func seedData() {
        // Add inventory items
        InventoryItem.create(in: context, name: "chicken", quantity: 2, unit: "lb", category: "Meat")
        InventoryItem.create(in: context, name: "rice", quantity: 3, unit: "cup", category: "Pantry")
        InventoryItem.create(in: context, name: "soy sauce", quantity: 1, unit: "cup", category: "Pantry")

        // Recipe 1: 100% match
        let r1 = Recipe.create(in: context, name: "Chicken Rice", cuisine: "Chinese", mealType: "Dinner", instructions: "Cook.")
        RecipeIngredient.create(in: context, name: "chicken", quantity: 1, unit: "lb", recipe: r1)
        RecipeIngredient.create(in: context, name: "rice", quantity: 1, unit: "cup", recipe: r1)

        // Recipe 2: 50% match (missing pasta)
        let r2 = Recipe.create(in: context, name: "Chicken Pasta", cuisine: "Italian", mealType: "Lunch", instructions: "Cook.")
        RecipeIngredient.create(in: context, name: "chicken", quantity: 1, unit: "lb", recipe: r2)
        RecipeIngredient.create(in: context, name: "pasta", quantity: 1, unit: "lb", recipe: r2)

        // Recipe 3: 0% match
        let r3 = Recipe.create(in: context, name: "Fish Tacos", cuisine: "Mexican", mealType: "Dinner", instructions: "Cook.")
        RecipeIngredient.create(in: context, name: "fish", quantity: 1, unit: "lb", recipe: r3)
        RecipeIngredient.create(in: context, name: "tortilla", quantity: 4, unit: "count", recipe: r3)

        try? context.save()
    }

    @Test("Load and score populates recipes sorted by match")
    @MainActor func loadAndScore() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        #expect(vm.scoredRecipes.count == 3)
        #expect(vm.scoredRecipes[0].recipe.name == "Chicken Rice")
        #expect(vm.scoredRecipes[0].matchPercent == 100.0)
        #expect(vm.scoredRecipes[1].recipe.name == "Chicken Pasta")
        #expect(vm.scoredRecipes[1].matchPercent == 50.0)
    }

    @Test("Quick trip recipes filtered correctly")
    @MainActor func quickTripFiltering() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        // Chicken Pasta has 1 missing (pasta) — qualifies as quick trip
        // Fish Tacos has 2 missing — qualifies as quick trip
        // Chicken Rice has 0 missing — not quick trip
        let quickNames = vm.quickTripRecipes.map { $0.recipe.name }
        #expect(quickNames.contains("Chicken Pasta"))
        #expect(quickNames.contains("Fish Tacos"))
        #expect(!quickNames.contains("Chicken Rice"))
    }

    @Test("Cuisine filter reduces results")
    @MainActor func cuisineFilter() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        vm.selectedCuisine = "Italian"
        #expect(vm.filteredRecipes.count == 1)
        #expect(vm.filteredRecipes[0].recipe.name == "Chicken Pasta")
    }

    @Test("Meal type filter reduces results")
    @MainActor func mealTypeFilter() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        vm.selectedMealType = "Dinner"
        #expect(vm.filteredRecipes.count == 2)
    }

    @Test("Clear filters shows all")
    @MainActor func clearFilters() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        vm.selectedCuisine = "Italian"
        #expect(vm.filteredRecipes.count == 1)

        vm.clearFilters()
        #expect(vm.filteredRecipes.count == 3)
    }

    @Test("Available cuisines computed from recipes")
    @MainActor func availableCuisines() {
        seedData()
        let vm = BrowseViewModel(context: context)
        vm.loadAndScore()

        #expect(vm.availableCuisines.contains("Chinese"))
        #expect(vm.availableCuisines.contains("Italian"))
        #expect(vm.availableCuisines.contains("Mexican"))
    }
}
