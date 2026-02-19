#if os(iOS)
import SwiftUI

struct RecipeDetailView: View {
    @State private var viewModel: RecipeDetailViewModel
    private let accentGreen = Color(red: 0.26, green: 0.36, blue: 0.15)

    init(scoredRecipe: ScoredRecipe) {
        _viewModel = State(initialValue: RecipeDetailViewModel(scoredRecipe: scoredRecipe))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                heroHeader
                contentBody
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private var resolvedImage: UIImage? {
        if let data = viewModel.imageData, let img = UIImage(data: data) {
            return img
        }
        if let name = viewModel.imageName {
            return UIImage(named: name)
        }
        return nil
    }

    // MARK: - Hero Header

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            if let uiImage = resolvedImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 300)
                    .clipped()
                    .overlay {
                        LinearGradient(
                            colors: [.clear, .clear, .black.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
            } else {
                LinearGradient(
                    colors: [accentGreen, accentGreen.opacity(0.8), .black.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 280)
                .overlay {
                    Image(systemName: cuisineIcon)
                        .font(.system(size: 100))
                        .foregroundStyle(.white.opacity(0.1))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.cuisine.uppercased())
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.8))

                Text(viewModel.recipeName.uppercased())
                    .font(.title.bold())
                    .tracking(0.5)
                    .foregroundStyle(.white)

                if viewModel.isGenerated {
                    Label("AI Generated", systemImage: "sparkles")
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.2), in: .capsule)
                }
            }
            .padding(20)
            .padding(.bottom, 8)
        }
    }

    private var cuisineIcon: String {
        switch viewModel.cuisine.lowercased() {
        case let c where c.contains("italian"): return "fork.knife"
        case let c where c.contains("chinese"), let c where c.contains("japanese"): return "takeoutbag.and.cup.and.straw"
        case let c where c.contains("mexican"): return "flame"
        case let c where c.contains("indian"): return "leaf"
        default: return "fork.knife"
        }
    }

    // MARK: - Content Body

    private var contentBody: some View {
        VStack(alignment: .leading, spacing: 24) {
            matchBadge
            infoGrid
            Divider()
            ingredientsSection
            Divider()
            instructionsSection
        }
        .padding(20)
        .background(.background)
    }

    // MARK: - Match Badge

    private var matchBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "chart.pie.fill")
            Text("\(Int(viewModel.matchPercent))% match")
                .fontWeight(.semibold)
        }
        .font(.subheadline)
        .foregroundStyle(matchColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(matchColor.opacity(0.1), in: .capsule)
    }

    private var matchColor: Color {
        switch viewModel.matchPercent {
        case 80...100: .green
        case 50..<80: .orange
        default: .red
        }
    }

    // MARK: - Info Grid

    private var infoGrid: some View {
        HStack(spacing: 0) {
            infoCell(label: "Meal", value: viewModel.mealType, icon: "clock")
            infoDivider
            infoCell(label: "Cuisine", value: viewModel.cuisine, icon: "globe")
            infoDivider
            infoCell(label: "Servings", value: "\(viewModel.servings)", icon: "person.2")
            infoDivider
            infoCell(
                label: "Match",
                value: "\(viewModel.scoredRecipe.matchedCount)/\(viewModel.scoredRecipe.totalCount)",
                icon: "checkmark.circle"
            )
        }
        .padding(.vertical, 12)
        .background(.fill.quaternary, in: .rect(cornerRadius: 12))
    }

    private func infoCell(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(accentGreen)
            Text(value)
                .font(.subheadline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var infoDivider: some View {
        Rectangle()
            .fill(.fill.tertiary)
            .frame(width: 1, height: 40)
    }

    // MARK: - Ingredients

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Ingredients")
                    .font(.title3.bold())
                Spacer()
                Text("\(viewModel.scoredRecipe.matchedCount) of \(viewModel.scoredRecipe.totalCount) in stock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(viewModel.ingredients) { ingredient in
                HStack(spacing: 12) {
                    Image(systemName: ingredient.isInInventory ? "checkmark.circle.fill" : "circle.dotted")
                        .font(.body)
                        .foregroundStyle(ingredient.isInInventory ? accentGreen : .orange)
                        .frame(width: 24)

                    Text(ingredient.name)
                        .font(.body)

                    Spacer()

                    Text("\(ingredient.quantity.formatted()) \(ingredient.unit)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 12)
                .background(
                    ingredient.isInInventory
                        ? accentGreen.opacity(0.05)
                        : Color.orange.opacity(0.05),
                    in: .rect(cornerRadius: 8)
                )
            }
        }
    }

    // MARK: - Instructions

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Instructions")
                .font(.title3.bold())

            let steps = viewModel.instructions
                .components(separatedBy: "\n")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .map { step in
                    // Strip leading "1. ", "2) ", etc. since UI shows numbered circles
                    step.replacing(/^\d+[\.\)]\s*/, with: "")
                }

            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(accentGreen, in: .circle)

                    Text(step)
                        .font(.body)
                        .lineSpacing(4)
                }
                .padding(.vertical, 4)
            }
        }
    }
}
#endif
