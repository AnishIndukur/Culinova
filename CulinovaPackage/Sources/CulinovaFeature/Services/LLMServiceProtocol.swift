public protocol LLMServiceProtocol: Sendable {
    var isAvailable: Bool { get async }
    func parseReceipt(ocrText: String) async throws -> [ScannedItem]
    func generateRecipes(from ingredients: [String], cuisine: String?, mealType: String?) async throws -> [RecipeData]
    func estimateShelfLife(itemName: String, category: String) async throws -> (days: Int, storage: String)
}
