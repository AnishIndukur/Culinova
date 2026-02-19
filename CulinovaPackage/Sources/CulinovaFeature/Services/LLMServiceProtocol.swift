public protocol LLMServiceProtocol: Sendable {
    var isAvailable: Bool { get async }
    func parseReceipt(ocrText: String) async throws -> [ScannedItem]
    func generateRecipe(from ingredients: [String], cuisine: String?, mealType: String?) async throws -> RecipeData
}
