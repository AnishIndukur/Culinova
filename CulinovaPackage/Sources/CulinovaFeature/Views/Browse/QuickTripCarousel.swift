#if os(iOS)
import SwiftUI

struct QuickTripCarousel: View {
    let recipes: [ScoredRecipe]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quick Trip")
                .font(.title3.bold())
                .padding(.horizontal)

            Text("Just a few ingredients away")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(recipes, id: \.recipe.id) { scored in
                        NavigationLink {
                            RecipeDetailView(scoredRecipe: scored)
                        } label: {
                            quickTripCard(scored)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func quickTripCard(_ scored: ScoredRecipe) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(scored.recipe.name)
                .font(.subheadline.bold())
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Text("Need \(scored.missingIngredients.count) more")
                .font(.caption.bold())
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 2) {
                ForEach(scored.missingIngredients, id: \.self) { name in
                    Text("+ \(name)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(width: 150, alignment: .leading)
        .padding()
        .background(.fill.quaternary, in: .rect(cornerRadius: 12))
    }
}
#endif
