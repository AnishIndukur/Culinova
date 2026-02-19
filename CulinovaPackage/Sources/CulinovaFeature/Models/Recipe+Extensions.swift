import CoreData

extension Recipe {
    @discardableResult
    public static func create(
        in context: NSManagedObjectContext,
        name: String,
        cuisine: String,
        mealType: String,
        instructions: String,
        servings: Int16 = 4,
        isGenerated: Bool = false,
        imageName: String? = nil,
        imageData: Data? = nil
    ) -> Recipe {
        let recipe = Recipe(context: context)
        recipe.id = UUID()
        recipe.name = name
        recipe.cuisine = cuisine
        recipe.mealType = mealType
        recipe.instructions = instructions
        recipe.servings = servings
        recipe.isGenerated = isGenerated
        recipe.imageName = imageName
        recipe.imageData = imageData
        recipe.dateCreated = Date()
        return recipe
    }

    public var ingredientArray: [RecipeIngredient] {
        let set = ingredients as? Set<RecipeIngredient> ?? []
        return set.sorted { $0.name < $1.name }
    }

    public static func sortedFetchRequest(by key: String = "name", ascending: Bool = true) -> NSFetchRequest<Recipe> {
        let request = NSFetchRequest<Recipe>(entityName: "Recipe")
        request.sortDescriptors = [NSSortDescriptor(key: key, ascending: ascending)]
        return request
    }
}

extension RecipeIngredient {
    @discardableResult
    public static func create(
        in context: NSManagedObjectContext,
        name: String,
        quantity: Double,
        unit: String,
        recipe: Recipe
    ) -> RecipeIngredient {
        let ingredient = RecipeIngredient(context: context)
        ingredient.id = UUID()
        ingredient.name = name
        ingredient.quantity = quantity
        ingredient.unit = unit
        ingredient.recipe = recipe
        return ingredient
    }
}
