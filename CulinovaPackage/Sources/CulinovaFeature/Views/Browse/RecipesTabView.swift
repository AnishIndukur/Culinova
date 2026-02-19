#if os(iOS)
import SwiftUI
import CoreData

public struct RecipesTabView: View {
    @State private var showGenerateSheet = false
    @State private var generateVM: GenerateRecipeViewModel
    @State private var savedRecipes: [ScoredRecipe] = []
    @State private var errorMessage: String?

    private let context: NSManagedObjectContext
    private let accentGreen = Color(red: 0.26, green: 0.36, blue: 0.15)

    public init(context: NSManagedObjectContext) {
        self.context = context
        _generateVM = State(initialValue: GenerateRecipeViewModel(context: context))
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    actionsSection
                    if !savedRecipes.isEmpty {
                        savedRecipesSection
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Recipes")
            .onAppear { loadSavedRecipes() }
            .sheet(isPresented: $showGenerateSheet) {
                loadSavedRecipes()
            } content: {
                GenerateRecipeSheet(viewModel: generateVM)
            }
            .alert("Error", isPresented: .init(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button {
                showGenerateSheet = true
            } label: {
                actionCard(
                    icon: "sparkles",
                    title: "Generate with AI",
                    subtitle: "Create recipes from your pantry ingredients",
                    color: .purple
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                BrowseView(context: context)
            } label: {
                actionCard(
                    icon: "book",
                    title: "Browse Curated Recipes",
                    subtitle: "Explore recipes matched to your inventory",
                    color: accentGreen
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }

    private func actionCard(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(color, in: .rect(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .background(.fill.quaternary, in: .rect(cornerRadius: 16))
    }

    // MARK: - Saved Recipes

    private var savedRecipesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My Recipes")
                .font(.title3.bold())
                .padding(.horizontal)

            LazyVStack(spacing: 10) {
                ForEach(savedRecipes, id: \.recipe.id) { scored in
                    NavigationLink {
                        RecipeDetailView(scoredRecipe: scored)
                    } label: {
                        savedRecipeRow(scored)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }

    private func savedRecipeRow(_ scored: ScoredRecipe) -> some View {
        HStack(spacing: 12) {
            if let uiImage = thumbnailImage(for: scored.recipe) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 56, height: 56)
                    .clipShape(.rect(cornerRadius: 10))
            } else {
                Image(systemName: "sparkles")
                    .font(.title3)
                    .foregroundStyle(.purple)
                    .frame(width: 56, height: 56)
                    .background(.purple.opacity(0.1), in: .rect(cornerRadius: 10))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(scored.recipe.name)
                    .font(.subheadline.bold())
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(scored.recipe.cuisine)
                    Text("·")
                    Text(scored.recipe.mealType)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Label("AI", systemImage: "sparkles")
                .font(.caption2.bold())
                .foregroundStyle(.purple)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.purple.opacity(0.1), in: .capsule)
        }
        .padding()
        .background(.fill.quaternary, in: .rect(cornerRadius: 12))
    }

    // MARK: - Helpers

    private func loadSavedRecipes() {
        let service = RecipeService(context: context)
        let inventoryService = InventoryService(context: context)
        do {
            let recipes = try service.fetchSavedRecipes()
            let inventory = try inventoryService.fetchAll()
            savedRecipes = MatchingEngine.score(recipes: recipes, against: inventory)
        } catch {
            errorMessage = "Failed to load recipes: \(error.localizedDescription)"
        }
    }

    private func thumbnailImage(for recipe: Recipe) -> UIImage? {
        if let data = recipe.imageData, let img = UIImage(data: data) {
            return img
        }
        if let name = recipe.imageName {
            return UIImage(named: name)
        }
        return nil
    }
}
#endif
