@testable import CulinovaFeature

final class MockLLMService: LLMServiceProtocol, @unchecked Sendable {
    var mockAvailable = true
    var mockItems: [ScannedItem] = []
    var mockRecipes: [RecipeData] = []
    var mockShelfLife: (days: Int, storage: String) = (days: 7, storage: "Fridge")
    var shouldThrow = false

    var isAvailable: Bool {
        get async { mockAvailable }
    }

    func parseReceipt(ocrText: String) async throws -> [ScannedItem] {
        if shouldThrow { throw LLMError.generationFailed }
        return mockItems
    }

    func generateRecipes(from ingredients: [String], cuisine: String?, mealType: String?) async throws -> [RecipeData] {
        if shouldThrow { throw LLMError.generationFailed }
        return mockRecipes
    }

    func estimateShelfLife(itemName: String, category: String) async throws -> (days: Int, storage: String) {
        if shouldThrow { throw LLMError.generationFailed }
        return mockShelfLife
    }
}
