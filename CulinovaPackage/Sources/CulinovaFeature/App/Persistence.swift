@preconcurrency import CoreData

public final class PersistenceController: Sendable {
    public static let shared = PersistenceController()
    public static let preview = PersistenceController(inMemory: true)

    public let container: NSPersistentContainer

    // Safety: The model is created once at static init time and never mutated afterward.
    // NSManagedObjectModel becomes immutable once used by a persistent store coordinator.
    nonisolated(unsafe) private static let model: NSManagedObjectModel = createManagedObjectModel()

    public init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Culinova", managedObjectModel: Self.model)

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data store failed to load: \(error)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
    }

    // MARK: - Programmatic Model

    private static func createManagedObjectModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // MARK: InventoryItem Entity
        let inventoryItem = NSEntityDescription()
        inventoryItem.name = "InventoryItem"
        inventoryItem.managedObjectClassName = "InventoryItem"

        let iiId = NSAttributeDescription()
        iiId.name = "id"
        iiId.attributeType = .UUIDAttributeType
        iiId.isOptional = false

        let iiName = NSAttributeDescription()
        iiName.name = "name"
        iiName.attributeType = .stringAttributeType
        iiName.isOptional = false
        iiName.defaultValue = ""

        let iiQuantity = NSAttributeDescription()
        iiQuantity.name = "quantity"
        iiQuantity.attributeType = .doubleAttributeType
        iiQuantity.isOptional = false
        iiQuantity.defaultValue = 1.0

        let iiUnit = NSAttributeDescription()
        iiUnit.name = "unit"
        iiUnit.attributeType = .stringAttributeType
        iiUnit.isOptional = false
        iiUnit.defaultValue = "count"

        let iiCategory = NSAttributeDescription()
        iiCategory.name = "category"
        iiCategory.attributeType = .stringAttributeType
        iiCategory.isOptional = false
        iiCategory.defaultValue = "Other"

        let iiDateAdded = NSAttributeDescription()
        iiDateAdded.name = "dateAdded"
        iiDateAdded.attributeType = .dateAttributeType
        iiDateAdded.isOptional = false

        let iiDateModified = NSAttributeDescription()
        iiDateModified.name = "dateModified"
        iiDateModified.attributeType = .dateAttributeType
        iiDateModified.isOptional = true

        let iiExpiryDate = NSAttributeDescription()
        iiExpiryDate.name = "expiryDate"
        iiExpiryDate.attributeType = .dateAttributeType
        iiExpiryDate.isOptional = true

        let iiStorageLocation = NSAttributeDescription()
        iiStorageLocation.name = "storageLocation"
        iiStorageLocation.attributeType = .stringAttributeType
        iiStorageLocation.isOptional = false
        iiStorageLocation.defaultValue = "Fridge"

        inventoryItem.properties = [iiId, iiName, iiQuantity, iiUnit, iiCategory, iiDateAdded, iiDateModified, iiExpiryDate, iiStorageLocation]

        // MARK: Recipe Entity
        let recipe = NSEntityDescription()
        recipe.name = "Recipe"
        recipe.managedObjectClassName = "Recipe"

        let rId = NSAttributeDescription()
        rId.name = "id"
        rId.attributeType = .UUIDAttributeType
        rId.isOptional = false

        let rName = NSAttributeDescription()
        rName.name = "name"
        rName.attributeType = .stringAttributeType
        rName.isOptional = false
        rName.defaultValue = ""

        let rCuisine = NSAttributeDescription()
        rCuisine.name = "cuisine"
        rCuisine.attributeType = .stringAttributeType
        rCuisine.isOptional = false
        rCuisine.defaultValue = ""

        let rMealType = NSAttributeDescription()
        rMealType.name = "mealType"
        rMealType.attributeType = .stringAttributeType
        rMealType.isOptional = false
        rMealType.defaultValue = ""

        let rInstructions = NSAttributeDescription()
        rInstructions.name = "instructions"
        rInstructions.attributeType = .stringAttributeType
        rInstructions.isOptional = false
        rInstructions.defaultValue = ""

        let rServings = NSAttributeDescription()
        rServings.name = "servings"
        rServings.attributeType = .integer16AttributeType
        rServings.isOptional = false
        rServings.defaultValue = 4

        let rIsGenerated = NSAttributeDescription()
        rIsGenerated.name = "isGenerated"
        rIsGenerated.attributeType = .booleanAttributeType
        rIsGenerated.isOptional = false
        rIsGenerated.defaultValue = false

        let rDateCreated = NSAttributeDescription()
        rDateCreated.name = "dateCreated"
        rDateCreated.attributeType = .dateAttributeType
        rDateCreated.isOptional = false

        // MARK: RecipeIngredient Entity
        let recipeIngredient = NSEntityDescription()
        recipeIngredient.name = "RecipeIngredient"
        recipeIngredient.managedObjectClassName = "RecipeIngredient"

        let riId = NSAttributeDescription()
        riId.name = "id"
        riId.attributeType = .UUIDAttributeType
        riId.isOptional = false

        let riName = NSAttributeDescription()
        riName.name = "name"
        riName.attributeType = .stringAttributeType
        riName.isOptional = false
        riName.defaultValue = ""

        let riQuantity = NSAttributeDescription()
        riQuantity.name = "quantity"
        riQuantity.attributeType = .doubleAttributeType
        riQuantity.isOptional = false
        riQuantity.defaultValue = 0.0

        let riUnit = NSAttributeDescription()
        riUnit.name = "unit"
        riUnit.attributeType = .stringAttributeType
        riUnit.isOptional = false
        riUnit.defaultValue = ""

        // MARK: Relationships
        let recipeToIngredients = NSRelationshipDescription()
        recipeToIngredients.name = "ingredients"
        recipeToIngredients.destinationEntity = recipeIngredient
        recipeToIngredients.isOptional = true
        recipeToIngredients.maxCount = 0 // to-many
        recipeToIngredients.deleteRule = .cascadeDeleteRule

        let ingredientToRecipe = NSRelationshipDescription()
        ingredientToRecipe.name = "recipe"
        ingredientToRecipe.destinationEntity = recipe
        ingredientToRecipe.maxCount = 1 // to-one
        ingredientToRecipe.deleteRule = .nullifyDeleteRule

        recipeToIngredients.inverseRelationship = ingredientToRecipe
        ingredientToRecipe.inverseRelationship = recipeToIngredients

        let rImageName = NSAttributeDescription()
        rImageName.name = "imageName"
        rImageName.attributeType = .stringAttributeType
        rImageName.isOptional = true

        let rImageData = NSAttributeDescription()
        rImageData.name = "imageData"
        rImageData.attributeType = .binaryDataAttributeType
        rImageData.isOptional = true
        rImageData.allowsExternalBinaryDataStorage = true

        recipe.properties = [rId, rName, rCuisine, rMealType, rInstructions, rServings, rIsGenerated, rDateCreated, rImageName, rImageData, recipeToIngredients]
        recipeIngredient.properties = [riId, riName, riQuantity, riUnit, ingredientToRecipe]

        model.entities = [inventoryItem, recipe, recipeIngredient]
        return model
    }
}
