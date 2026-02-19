import Foundation

public enum StorageLocation: String, CaseIterable, Sendable {
    case fridge = "Fridge"
    case freezer = "Freezer"
    case pantry = "Pantry"
    case counter = "Counter"
}

public struct ShelfLifeEstimate: Sendable {
    public let days: Int
    public let storage: StorageLocation
}

/// Granular shelf life estimation based on item name and category.
/// Used as a fallback when the LLM is unavailable.
public enum ShelfLifeDefaults {

    // MARK: - Public API

    /// Estimate shelf life for a given item name and category.
    /// Checks specific item keywords first, then falls back to category defaults.
    public static func estimate(name: String, category: String, storage: StorageLocation? = nil) -> ShelfLifeEstimate {
        let lower = name.lowercased()

        // Check specific item matches first (most granular)
        if let specific = matchSpecificItem(lower) {
            // If user specified a storage location, adjust the estimate
            if let storage, storage != specific.storage {
                return ShelfLifeEstimate(days: adjustForStorage(baseDays: specific.days, from: specific.storage, to: storage), storage: storage)
            }
            return specific
        }

        // Fall back to category defaults
        let categoryEstimate = categoryDefault(category)
        if let storage, storage != categoryEstimate.storage {
            return ShelfLifeEstimate(days: adjustForStorage(baseDays: categoryEstimate.days, from: categoryEstimate.storage, to: storage), storage: storage)
        }
        return categoryEstimate
    }

    /// Compute an expiry date from now.
    public static func expiryDate(name: String, category: String, storage: StorageLocation? = nil) -> Date {
        let est = estimate(name: name, category: category, storage: storage)
        return Calendar.current.date(byAdding: .day, value: est.days, to: Date()) ?? Date()
    }

    /// Suggest the best storage location for an item.
    public static func suggestedStorage(name: String, category: String) -> StorageLocation {
        let lower = name.lowercased()
        if let specific = matchSpecificItem(lower) {
            return specific.storage
        }
        return categoryDefault(category).storage
    }

    // MARK: - Specific Item Matching

    private static func matchSpecificItem(_ name: String) -> ShelfLifeEstimate? {
        // Produce - Fruits
        for keyword in ["banana", "bananas"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .counter)
        }
        for keyword in ["apple", "apples"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 21, storage: .fridge)
        }
        for keyword in ["avocado"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 4, storage: .counter)
        }
        for keyword in ["berries", "strawberr", "blueberr", "raspberr", "blackberr"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["grape"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["orange", "lemon", "lime", "grapefruit", "citrus"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 21, storage: .fridge)
        }
        for keyword in ["mango", "papaya", "pineapple", "kiwi"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["melon", "watermelon", "cantaloupe", "honeydew"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["peach", "plum", "nectarine", "apricot"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["pear"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["cherry", "cherries"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }

        // Produce - Vegetables
        for keyword in ["lettuce", "spinach", "arugula", "kale", "mixed greens", "salad"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["tomato"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .counter)
        }
        for keyword in ["cucumber"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["bell pepper", "pepper"] where name.contains(keyword) && !name.contains("black pepper") && !name.contains("pepper sauce") {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["broccoli", "cauliflower"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["carrot"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 21, storage: .fridge)
        }
        for keyword in ["celery"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
        for keyword in ["onion"] where name.contains(keyword) && !name.contains("green onion") && !name.contains("onion powder") {
            return ShelfLifeEstimate(days: 30, storage: .pantry)
        }
        for keyword in ["green onion", "scallion"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["garlic"] where name.contains(keyword) && !name.contains("garlic powder") && !name.contains("garlic salt") {
            return ShelfLifeEstimate(days: 21, storage: .pantry)
        }
        for keyword in ["potato", "potatoes"] where name.contains(keyword) && !name.contains("sweet potato") {
            return ShelfLifeEstimate(days: 21, storage: .pantry)
        }
        for keyword in ["sweet potato"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .pantry)
        }
        for keyword in ["mushroom"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["zucchini", "squash", "eggplant"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["corn"] where name.contains(keyword) && !name.contains("canned") && !name.contains("corn starch") {
            return ShelfLifeEstimate(days: 3, storage: .fridge)
        }
        for keyword in ["asparagus"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 4, storage: .fridge)
        }
        for keyword in ["cabbage"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
        for keyword in ["ginger"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 21, storage: .fridge)
        }
        for keyword in ["herb", "basil", "cilantro", "parsley", "dill", "mint", "thyme", "rosemary"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }

        // Dairy
        for keyword in ["milk"] where name.contains(keyword) && !name.contains("coconut milk") && !name.contains("almond milk") && !name.contains("oat milk") {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["almond milk", "oat milk", "soy milk"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 10, storage: .fridge)
        }
        for keyword in ["yogurt", "yoghurt"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
        for keyword in ["cream cheese"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
        for keyword in ["sour cream"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
        for keyword in ["heavy cream", "whipping cream", "cream"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 10, storage: .fridge)
        }
        for keyword in ["butter"] where name.contains(keyword) && !name.contains("peanut butter") && !name.contains("almond butter") {
            return ShelfLifeEstimate(days: 30, storage: .fridge)
        }
        for keyword in ["cheddar", "mozzarella", "swiss", "provolone", "gouda", "parmesan", "hard cheese"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 28, storage: .fridge)
        }
        for keyword in ["brie", "camembert", "soft cheese", "ricotta", "cottage cheese", "feta"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["cheese"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 21, storage: .fridge)
        }
        for keyword in ["egg"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 28, storage: .fridge)
        }

        // Meat & Seafood
        for keyword in ["chicken breast", "chicken thigh", "chicken drumstick", "chicken wing"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 2, storage: .fridge)
        }
        for keyword in ["whole chicken"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 2, storage: .fridge)
        }
        for keyword in ["ground beef", "ground turkey", "ground pork", "ground chicken", "mince"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 2, storage: .fridge)
        }
        for keyword in ["steak", "beef"] where name.contains(keyword) && !name.contains("jerky") {
            return ShelfLifeEstimate(days: 4, storage: .fridge)
        }
        for keyword in ["pork chop", "pork loin", "pork tender"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 4, storage: .fridge)
        }
        for keyword in ["bacon"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["sausage", "hot dog", "bratwurst"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["deli", "lunch meat", "ham", "turkey breast", "salami"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .fridge)
        }
        for keyword in ["salmon", "tuna", "cod", "tilapia", "shrimp", "fish", "seafood", "crab", "lobster", "scallop"] where name.contains(keyword) {
            if name.contains("canned") { return ShelfLifeEstimate(days: 730, storage: .pantry) }
            return ShelfLifeEstimate(days: 2, storage: .fridge)
        }
        for keyword in ["tofu"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }

        // Bread & Bakery
        for keyword in ["bread", "baguette", "roll", "bun", "pita"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .counter)
        }
        for keyword in ["tortilla", "wrap"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .pantry)
        }
        for keyword in ["bagel", "english muffin", "croissant"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 5, storage: .counter)
        }
        for keyword in ["cake", "pastry", "muffin", "donut"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 3, storage: .counter)
        }

        // Pantry - Canned & Preserved
        for keyword in ["canned", "can of"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 730, storage: .pantry)
        }
        for keyword in ["tomato sauce", "marinara", "pasta sauce", "salsa"] where name.contains(keyword) {
            if name.contains("fresh") { return ShelfLifeEstimate(days: 5, storage: .fridge) }
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["peanut butter", "almond butter", "nut butter"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 90, storage: .pantry)
        }
        for keyword in ["jam", "jelly", "preserve", "marmalade"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["honey"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 730, storage: .pantry)
        }
        for keyword in ["maple syrup"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }

        // Pantry - Dry Goods
        for keyword in ["rice"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["pasta", "spaghetti", "penne", "macaroni", "noodle", "ramen"] where name.contains(keyword) {
            if name.contains("fresh") { return ShelfLifeEstimate(days: 3, storage: .fridge) }
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["flour"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["sugar"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 730, storage: .pantry)
        }
        for keyword in ["cereal", "oats", "oatmeal", "granola"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["beans", "lentils", "chickpeas"] where name.contains(keyword) && !name.contains("canned") && !name.contains("green beans") {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["nuts", "almonds", "walnuts", "cashews", "pecans", "peanuts"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 90, storage: .pantry)
        }
        for keyword in ["chips", "crackers", "pretzels"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 60, storage: .pantry)
        }
        for keyword in ["cooking oil", "olive oil", "vegetable oil", "canola oil", "coconut oil"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["vinegar"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 730, storage: .pantry)
        }
        for keyword in ["soy sauce", "fish sauce", "worcestershire", "hot sauce", "ketchup", "mustard", "mayo", "mayonnaise"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["spice", "cumin", "paprika", "cinnamon", "oregano", "chili powder", "turmeric", "curry"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["salt"] where name.contains(keyword) && !name.contains("salted") {
            return ShelfLifeEstimate(days: 1825, storage: .pantry)
        }
        for keyword in ["pepper"] where name == keyword || name.contains("black pepper") || name.contains("ground pepper") {
            return ShelfLifeEstimate(days: 730, storage: .pantry)
        }
        for keyword in ["baking soda", "baking powder"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["chocolate", "cocoa"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }

        // Beverages
        for keyword in ["juice"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }
        for keyword in ["soda", "sparkling water", "tonic"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["beer", "wine"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["coffee"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .pantry)
        }
        for keyword in ["tea"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 365, storage: .pantry)
        }
        for keyword in ["coconut milk"] where name.contains(keyword) {
            if name.contains("canned") { return ShelfLifeEstimate(days: 365, storage: .pantry) }
            return ShelfLifeEstimate(days: 7, storage: .fridge)
        }

        // Frozen
        for keyword in ["frozen", "ice cream"] where name.contains(keyword) {
            return ShelfLifeEstimate(days: 180, storage: .freezer)
        }

        return nil
    }

    // MARK: - Category Defaults

    private static func categoryDefault(_ category: String) -> ShelfLifeEstimate {
        switch category {
        case "Produce":     return ShelfLifeEstimate(days: 7, storage: .fridge)
        case "Dairy":       return ShelfLifeEstimate(days: 10, storage: .fridge)
        case "Meat":        return ShelfLifeEstimate(days: 3, storage: .fridge)
        case "Pantry":      return ShelfLifeEstimate(days: 180, storage: .pantry)
        case "Frozen":      return ShelfLifeEstimate(days: 180, storage: .freezer)
        case "Beverages":   return ShelfLifeEstimate(days: 14, storage: .fridge)
        default:            return ShelfLifeEstimate(days: 14, storage: .fridge)
        }
    }

    // MARK: - Storage Adjustment

    /// Adjusts shelf life when user changes storage from the default.
    private static func adjustForStorage(baseDays: Int, from original: StorageLocation, to target: StorageLocation) -> Int {
        let multiplier: Double
        switch (original, target) {
        case (_, .freezer):
            // Moving to freezer dramatically extends shelf life
            multiplier = max(Double(baseDays), 1) > 14 ? 2.0 : Double(90) / max(Double(baseDays), 1)
            return max(Int(Double(baseDays) * multiplier), 90)
        case (.freezer, _):
            // Moving out of freezer to fridge/pantry — short window
            return min(baseDays, 3)
        case (.fridge, .counter), (.fridge, .pantry):
            // Moving from fridge to room temp — shorter
            return max(baseDays / 3, 1)
        case (.counter, .fridge), (.pantry, .fridge):
            // Moving to fridge — extends a bit
            return Int(Double(baseDays) * 1.5)
        default:
            return baseDays
        }
    }
}
