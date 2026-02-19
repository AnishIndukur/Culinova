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

    // Generation state
    public var isGenerating = false
    public var generatedRecipe: RecipeData?
    public var generateCuisine: String = ""
    public var generateMealType: String = ""

    private let recipeService: RecipeService
    private let inventoryService: InventoryService
    private let llmService: LLMServiceProtocol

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

    public var inventoryNames: [String] {
        (try? inventoryService.fetchAll().map { $0.name }) ?? []
    }

    public var isLLMAvailable: Bool {
        get async {
            await llmService.isAvailable
        }
    }

    public init(context: NSManagedObjectContext) {
        self.recipeService = RecipeService(context: context)
        self.inventoryService = InventoryService(context: context)
        self.llmService = LLMService()
    }

    // Test-only initializer
    init(recipeService: RecipeService, inventoryService: InventoryService, llmService: LLMServiceProtocol = LLMService()) {
        self.recipeService = recipeService
        self.inventoryService = inventoryService
        self.llmService = llmService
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

    public func generateRecipe() async {
        let names = inventoryNames
        guard !names.isEmpty else {
            errorMessage = "Add items to your inventory first."
            return
        }

        isGenerating = true
        generatedRecipe = nil

        do {
            let cuisine: String? = generateCuisine.isEmpty ? nil : generateCuisine
            let mealType: String? = generateMealType.isEmpty ? nil : generateMealType
            let recipe = try await llmService.generateRecipe(from: names, cuisine: cuisine, mealType: mealType)
            generatedRecipe = recipe
        } catch {
            errorMessage = "Failed to generate recipe: \(error.localizedDescription)"
        }

        isGenerating = false
    }

    public func saveGeneratedRecipe() {
        guard let recipe = generatedRecipe else { return }
        do {
            try recipeService.save(recipe)
            generatedRecipe = nil
            showGenerateSheet = false
            generateCuisine = ""
            generateMealType = ""
            loadAndScore()
        } catch {
            errorMessage = "Failed to save recipe: \(error.localizedDescription)"
        }
    }
}
