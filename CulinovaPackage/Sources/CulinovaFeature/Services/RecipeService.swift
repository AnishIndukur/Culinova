import CoreData

@MainActor
public final class RecipeService {
    private let context: NSManagedObjectContext

    public init(context: NSManagedObjectContext) {
        self.context = context
    }

    public func fetchAll() throws -> [Recipe] {
        let request = Recipe.sortedFetchRequest()
        return try context.fetch(request)
    }

    public func fetch(cuisine: String? = nil, mealType: String? = nil) throws -> [Recipe] {
        let request = Recipe.sortedFetchRequest()
        var predicates: [NSPredicate] = []
        if let cuisine, !cuisine.isEmpty {
            predicates.append(NSPredicate(format: "cuisine ==[cd] %@", cuisine))
        }
        if let mealType, !mealType.isEmpty {
            predicates.append(NSPredicate(format: "mealType ==[cd] %@", mealType))
        }
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        return try context.fetch(request)
    }

    @discardableResult
    public func save(_ data: RecipeData) throws -> Recipe {
        let recipe = Recipe.create(
            in: context,
            name: data.name,
            cuisine: data.cuisine,
            mealType: data.mealType,
            instructions: data.instructions,
            servings: Int16(data.servings),
            isGenerated: data.isGenerated,
            imageData: data.imageData
        )
        for ing in data.ingredients {
            RecipeIngredient.create(
                in: context,
                name: ing.name,
                quantity: ing.quantity,
                unit: ing.unit,
                recipe: recipe
            )
        }
        try context.save()
        return recipe
    }

    public func fetchSavedRecipes() throws -> [Recipe] {
        let request = Recipe.sortedFetchRequest(by: "dateCreated", ascending: false)
        request.predicate = NSPredicate(format: "isGenerated == YES")
        return try context.fetch(request)
    }

    public func delete(_ recipe: Recipe) throws {
        context.delete(recipe)
        try context.save()
    }
}
