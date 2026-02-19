import CoreData
#if os(iOS)
import ImagePlayground
import UIKit
#endif

@MainActor @Observable
public final class GenerateRecipeViewModel {
    public var isGenerating = false
    public var isGeneratingImages = false
    public var generatedRecipes: [RecipeData] = []
    public var selectedIndices: Set<Int> = []
    public var generateCuisine: String = ""
    public var generateMealType: String = ""
    public var errorMessage: String?

    private let recipeService: RecipeService
    private let inventoryService: InventoryService
    private let llmService: LLMServiceProtocol

    public var inventoryNames: [String] {
        (try? inventoryService.fetchAll().map { $0.name }) ?? []
    }

    public var hasResults: Bool { !generatedRecipes.isEmpty }

    public var selectedCount: Int { selectedIndices.count }

    public init(context: NSManagedObjectContext) {
        self.recipeService = RecipeService(context: context)
        self.inventoryService = InventoryService(context: context)
        self.llmService = LLMService()
    }

    init(recipeService: RecipeService, inventoryService: InventoryService, llmService: LLMServiceProtocol) {
        self.recipeService = recipeService
        self.inventoryService = inventoryService
        self.llmService = llmService
    }

    public func toggleSelection(_ index: Int) {
        if selectedIndices.contains(index) {
            selectedIndices.remove(index)
        } else {
            selectedIndices.insert(index)
        }
    }

    public func isSelected(_ index: Int) -> Bool {
        selectedIndices.contains(index)
    }

    public func generateRecipes() async {
        let names = inventoryNames
        guard !names.isEmpty else {
            errorMessage = "Add items to your inventory first."
            return
        }

        isGenerating = true
        generatedRecipes = []
        selectedIndices = []

        do {
            let cuisine: String? = generateCuisine.isEmpty ? nil : generateCuisine
            let mealType: String? = generateMealType.isEmpty ? nil : generateMealType
            generatedRecipes = try await llmService.generateRecipes(from: names, cuisine: cuisine, mealType: mealType)
        } catch {
            errorMessage = "Failed to generate recipes: \(error.localizedDescription)"
        }

        isGenerating = false

        // Automatically generate images for all recipes
        if !generatedRecipes.isEmpty {
            await generateImagesForRecipes()
        }
    }

    public func saveSelectedRecipes() {
        for index in selectedIndices.sorted() {
            guard index < generatedRecipes.count else { continue }
            do {
                try recipeService.save(generatedRecipes[index])
            } catch {
                errorMessage = "Failed to save recipe: \(error.localizedDescription)"
                return
            }
        }
        generatedRecipes = []
        selectedIndices = []
        generateCuisine = ""
        generateMealType = ""
    }

    public func reset() {
        generatedRecipes = []
        selectedIndices = []
        isGenerating = false
        isGeneratingImages = false
        generateCuisine = ""
        generateMealType = ""
    }

    // MARK: - Image Generation

    private func generateImagesForRecipes() async {
        #if os(iOS)
        guard let creator = try? await ImageCreator() else { return }

        isGeneratingImages = true

        await withTaskGroup(of: (Int, Data?).self) { group in
            for (index, recipe) in generatedRecipes.enumerated() {
                group.addTask {
                    let concept = ImagePlaygroundConcept.text(
                        "A beautifully plated dish of \(recipe.name), \(recipe.cuisine) cuisine"
                    )
                    do {
                        for try await image in creator.images(for: [concept], style: .animation, limit: 1) {
                            let uiImage = UIImage(cgImage: image.cgImage)
                            let data = uiImage.jpegData(compressionQuality: 0.8)
                            return (index, data)
                        }
                    } catch {
                        // Image generation failed for this recipe — skip silently
                    }
                    return (index, nil)
                }
            }

            for await (index, data) in group {
                if let data, index < generatedRecipes.count {
                    generatedRecipes[index].imageData = data
                }
            }
        }

        isGeneratingImages = false
        #endif
    }
}
