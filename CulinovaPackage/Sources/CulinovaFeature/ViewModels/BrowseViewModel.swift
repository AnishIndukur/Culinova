import CoreData

@MainActor @Observable
public final class BrowseViewModel {
    public var scoredRecipes: [ScoredRecipe] = []
    public var quickTripRecipes: [ScoredRecipe] = []
    public var selectedCuisine: String = ""
    public var selectedMealType: String = ""
    public var showFilterSheet = false
    public var showGenerateSheet = false
    public var errorMessage: String?

    private let recipeService: RecipeService
    private let inventoryService: InventoryService

    public var availableCuisines: [String] {
        let cuisines = Set(scoredRecipes.map { $0.recipe.cuisine })
        return cuisines.sorted()
    }

    public var availableMealTypes: [String] {
        let types = Set(scoredRecipes.map { $0.recipe.mealType })
        return types.sorted()
    }

    public var filteredRecipes: [ScoredRecipe] {
        scoredRecipes.filter { scored in
            let cuisineMatch = selectedCuisine.isEmpty || scored.recipe.cuisine == selectedCuisine
            let mealMatch = selectedMealType.isEmpty || scored.recipe.mealType == selectedMealType
            return cuisineMatch && mealMatch
        }
    }

    public init(context: NSManagedObjectContext) {
        self.recipeService = RecipeService(context: context)
        self.inventoryService = InventoryService(context: context)
    }

    // Test-only initializer
    init(recipeService: RecipeService, inventoryService: InventoryService) {
        self.recipeService = recipeService
        self.inventoryService = inventoryService
    }

    public func loadAndScore() {
        do {
            let recipes = try recipeService.fetchAll()
            let inventory = try inventoryService.fetchAll()
            let scored = MatchingEngine.score(recipes: recipes, against: inventory)
            self.scoredRecipes = scored
            self.quickTripRecipes = scored.filter { $0.isQuickTrip }
        } catch {
            errorMessage = "Failed to load recipes: \(error.localizedDescription)"
        }
    }

    public func clearFilters() {
        selectedCuisine = ""
        selectedMealType = ""
    }
}
