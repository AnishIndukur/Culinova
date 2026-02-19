#if os(iOS)
import SwiftUI

struct GenerateRecipeSheet: View {
    @Bindable var viewModel: GenerateRecipeViewModel
    @Environment(\.dismiss) private var dismiss
    private let accentGreen = Color(red: 0.26, green: 0.36, blue: 0.15)

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.hasResults {
                    recipeSelectionList
                } else {
                    generateForm
                }
            }
            .navigationTitle("Generate Recipes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.reset()
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Generate Form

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
                        await viewModel.generateRecipes()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if viewModel.isGenerating {
                            ProgressView()
                                .padding(.trailing, 8)
                            Text("Generating 5 recipes...")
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

    // MARK: - Recipe Selection List

    private var recipeSelectionList: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    if viewModel.isGeneratingImages {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Generating images...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 8)
                    } else {
                        Text("Pick the recipes you'd like to save")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                    }

                    ForEach(Array(viewModel.generatedRecipes.enumerated()), id: \.offset) { index, recipe in
                        recipeCard(recipe, index: index)
                            .onTapGesture {
                                withAnimation(.snappy(duration: 0.2)) {
                                    viewModel.toggleSelection(index)
                                }
                            }
                    }
                }
                .padding()
            }

            // Save bar
            if viewModel.selectedCount > 0 {
                saveBar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy(duration: 0.2), value: viewModel.selectedCount)
    }

    private func recipeCard(_ recipe: RecipeData, index: Int) -> some View {
        let selected = viewModel.isSelected(index)
        return HStack(spacing: 12) {
            // Image thumbnail
            recipeImage(recipe)

            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.name)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Label(recipe.cuisine, systemImage: "globe")
                    Label(recipe.mealType, systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(recipe.ingredients.map(\.name).joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text("\(recipe.ingredients.count) ingredients · \(recipe.servings) servings")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(selected ? accentGreen : .secondary)
        }
        .padding()
        .background(
            selected ? accentGreen.opacity(0.08) : Color(.systemBackground),
            in: .rect(cornerRadius: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(selected ? accentGreen : Color.secondary.opacity(0.2), lineWidth: selected ? 2 : 1)
        )
    }

    @ViewBuilder
    private func recipeImage(_ recipe: RecipeData) -> some View {
        if let data = recipe.imageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 10))
                .transition(.opacity)
        } else if viewModel.isGeneratingImages {
            ZStack {
                Color.purple.opacity(0.1)
                ProgressView()
                    .scaleEffect(0.7)
            }
            .frame(width: 64, height: 64)
            .clipShape(.rect(cornerRadius: 10))
        } else {
            Image(systemName: "fork.knife")
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 64, height: 64)
                .background(.fill.quaternary, in: .rect(cornerRadius: 10))
        }
    }

    private var saveBar: some View {
        VStack(spacing: 0) {
            Divider()
            Button {
                viewModel.saveSelectedRecipes()
                dismiss()
            } label: {
                Text("Save \(viewModel.selectedCount) Recipe\(viewModel.selectedCount == 1 ? "" : "s")")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(accentGreen, in: .rect(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
            .padding()
        }
        .background(.bar)
    }
}
#endif
