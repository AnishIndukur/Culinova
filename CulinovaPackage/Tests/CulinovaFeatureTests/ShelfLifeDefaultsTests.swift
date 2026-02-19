import Foundation
import Testing
@testable import CulinovaFeature

struct ShelfLifeDefaultsTests {

    @Test("Specific items get precise estimates")
    func specificItems() {
        let chicken = ShelfLifeDefaults.estimate(name: "chicken breast", category: "Meat")
        #expect(chicken.days == 2)
        #expect(chicken.storage == .fridge)

        let bananas = ShelfLifeDefaults.estimate(name: "bananas", category: "Produce")
        #expect(bananas.days == 5)
        #expect(bananas.storage == .counter)

        let apples = ShelfLifeDefaults.estimate(name: "apples", category: "Produce")
        #expect(apples.days == 21)
        #expect(apples.storage == .fridge)

        let rice = ShelfLifeDefaults.estimate(name: "rice", category: "Pantry")
        #expect(rice.days == 365)
        #expect(rice.storage == .pantry)

        let milk = ShelfLifeDefaults.estimate(name: "milk", category: "Dairy")
        #expect(milk.days == 7)
        #expect(milk.storage == .fridge)

        let eggs = ShelfLifeDefaults.estimate(name: "eggs", category: "Dairy")
        #expect(eggs.days == 28)
        #expect(eggs.storage == .fridge)
    }

    @Test("Unknown items fall back to category")
    func categoryFallback() {
        let mystery = ShelfLifeDefaults.estimate(name: "dragon fruit", category: "Produce")
        #expect(mystery.days == 7)
        #expect(mystery.storage == .fridge)

        let pantryItem = ShelfLifeDefaults.estimate(name: "quinoa", category: "Pantry")
        #expect(pantryItem.days == 180)
        #expect(pantryItem.storage == .pantry)
    }

    @Test("Freezer storage extends shelf life")
    func freezerExtends() {
        let chickenFridge = ShelfLifeDefaults.estimate(name: "chicken breast", category: "Meat")
        let chickenFreezer = ShelfLifeDefaults.estimate(name: "chicken breast", category: "Meat", storage: .freezer)
        #expect(chickenFreezer.days > chickenFridge.days)
        #expect(chickenFreezer.days >= 90)
    }

    @Test("Suggested storage matches specific items")
    func suggestedStorage() {
        let bananaStorage = ShelfLifeDefaults.suggestedStorage(name: "bananas", category: "Produce")
        #expect(bananaStorage == .counter)

        let milkStorage = ShelfLifeDefaults.suggestedStorage(name: "milk", category: "Dairy")
        #expect(milkStorage == .fridge)

        let riceStorage = ShelfLifeDefaults.suggestedStorage(name: "rice", category: "Pantry")
        #expect(riceStorage == .pantry)
    }

    @Test("Expiry date computed correctly")
    func expiryDate() {
        let date = ShelfLifeDefaults.expiryDate(name: "milk", category: "Dairy")
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: date)).day!
        #expect(days == 7)
    }

    @Test("Canned items get long shelf life")
    func cannedItems() {
        let canned = ShelfLifeDefaults.estimate(name: "canned tuna", category: "Pantry")
        #expect(canned.days >= 365)
        #expect(canned.storage == .pantry)
    }

    @Test("Ground beef gets short shelf life")
    func groundBeef() {
        let beef = ShelfLifeDefaults.estimate(name: "ground beef", category: "Meat")
        #expect(beef.days == 2)
        #expect(beef.storage == .fridge)
    }

    @Test("Bread defaults to counter")
    func breadStorage() {
        let bread = ShelfLifeDefaults.estimate(name: "bread", category: "Pantry")
        #expect(bread.days == 5)
        #expect(bread.storage == .counter)
    }
}
