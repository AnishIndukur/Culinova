import CoreData

@objc(Recipe)
public class Recipe: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var cuisine: String
    @NSManaged public var mealType: String
    @NSManaged public var instructions: String
    @NSManaged public var servings: Int16
    @NSManaged public var isGenerated: Bool
    @NSManaged public var dateCreated: Date
    @NSManaged public var imageName: String?
    @NSManaged public var imageData: Data?
    @NSManaged public var ingredients: NSSet?
}
