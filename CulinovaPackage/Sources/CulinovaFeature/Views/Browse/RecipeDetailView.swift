#if os(iOS)
import SwiftUI

struct RecipeDetailView: View {
    @State private var viewModel: RecipeDetailViewModel

    init(scoredRecipe: ScoredRecipe) {
        _viewModel = State(initialValue: RecipeDetailViewModel(scoredRecipe: scoredRecipe))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                ingredientsSection
                instructionsSection
            }
            .padding()
        }
        .navigationTitle(viewModel.recipeName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                matchBadge
                Spacer()
                if viewModel.isGenerated {
                    Label("AI Generated", systemImage: "sparkles")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.purple.opacity(0.1), in: .capsule)
                }
            }

            HStack(spacing: 12) {
                Label(viewModel.cuisine, systemImage: "globe")
                    .font(.subheadline)
                Label(viewModel.mealType, systemImage: "clock")
                    .font(.subheadline)
                Label("\(viewModel.servings) servings", systemImage: "person.2")
                    .font(.subheadline)
            }
            .foregroundStyle(.secondary)
        }
    }

    private var matchBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "chart.pie.fill")
            Text("\(Int(viewModel.matchPercent))% match")
                .fontWeight(.semibold)
        }
        .font(.subheadline)
        .foregroundStyle(matchColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(matchColor.opacity(0.1), in: .capsule)
    }

    private var matchColor: Color {
        switch viewModel.matchPercent {
        case 80...100: .green
        case 50..<80: .orange
        default: .red
        }
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ingredients")
                .font(.title3.bold())

            ForEach(viewModel.ingredients) { ingredient in
                HStack {
                    Image(systemName: ingredient.isInInventory ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(ingredient.isInInventory ? .green : .red)

                    Text(ingredient.name)
                        .foregroundStyle(ingredient.isInInventory ? .primary : .secondary)

                    Spacer()

                    Text("\(ingredient.quantity.formatted()) \(ingredient.unit)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Instructions")
                .font(.title3.bold())

            let steps = viewModel.instructions
                .components(separatedBy: "\n")
                .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }

            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(.blue, in: .circle)

                    Text(step)
                        .font(.body)
                }
                .padding(.vertical, 2)
            }
        }
    }
}
#endif
