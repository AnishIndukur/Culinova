#if os(iOS)
import SwiftUI

struct GenerateRecipeSheet: View {
    @Bindable var viewModel: BrowseViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let recipe = viewModel.generatedRecipe {
                    generatedPreview(recipe)
                } else {
                    generateForm
                }
            }
            .navigationTitle("Generate Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.generatedRecipe = nil
                        dismiss()
                    }
                }
            }
        }
    }

    private var generateForm: some View {
        Form {
            Section("Your Ingredients") {
                let names = viewModel.inventoryNames
                if names.isEmpty {
                    Text("No items in inventory")
                        .foregroundStyle(.secondary)
                } else {
                    Text(names.joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Preferences (Optional)") {
                TextField("Cuisine (e.g., Italian, Mexican)", text: $viewModel.generateCuisine)
                TextField("Meal type (e.g., Dinner, Lunch)", text: $viewModel.generateMealType)
            }

            Section {
                Button {
                    Task {
                        await viewModel.generateRecipe()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isGenerating {
                            ProgressView()
                                .padding(.trailing, 8)
                            Text("Generating...")
                        } else {
                            Label("Generate with AI", systemImage: "sparkles")
                        }
                        Spacer()
                    }
                }
                .disabled(viewModel.isGenerating || viewModel.inventoryNames.isEmpty)
            }
        }
    }

    private func generatedPreview(_ recipe: RecipeData) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(recipe.name)
                        .font(.title2.bold())
                    Spacer()
                    Label("AI Generated", systemImage: "sparkles")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.purple.opacity(0.1), in: .capsule)
                }

                HStack(spacing: 12) {
                    Label(recipe.cuisine, systemImage: "globe")
                    Label(recipe.mealType, systemImage: "clock")
                    Label("\(recipe.servings) servings", systemImage: "person.2")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Divider()

                Text("Ingredients")
                    .font(.headline)

                ForEach(recipe.ingredients, id: \.name) { ingredient in
                    HStack {
                        Text(ingredient.name)
                        Spacer()
                        Text("\(ingredient.quantity.formatted()) \(ingredient.unit)")
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }

                Divider()

                Text("Instructions")
                    .font(.headline)

                Text(recipe.instructions)
                    .font(.body)

                Button {
                    viewModel.saveGeneratedRecipe()
                } label: {
                    Text("Save to Recipes")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.tint, in: .rect(cornerRadius: 12))
                        .foregroundStyle(.white)
                }
                .padding(.top, 8)
            }
            .padding()
        }
    }
}
#endif
