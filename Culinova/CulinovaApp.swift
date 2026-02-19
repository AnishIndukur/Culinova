import SwiftUI
import CulinovaFeature

@main
struct CulinovaApp: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Scan", systemImage: "camera") {
                    ScanView(context: persistence.container.viewContext)
                }
                Tab("Inventory", systemImage: "list.bullet") {
                    InventoryListView(context: persistence.container.viewContext)
                }
                Tab("Recipes", systemImage: "fork.knife") {
                    RecipesTabView(context: persistence.container.viewContext)
                }
            }
            .environment(\.managedObjectContext, persistence.container.viewContext)
            .task {
                SeedRecipeLoader.seedIfNeeded(context: persistence.container.viewContext)
            }
        }
    }
}
