#if os(iOS)
import SwiftUI
import CoreData

public struct BrowseView: View {
    @State private var viewModel: BrowseViewModel

    public init(context: NSManagedObjectContext) {
        _viewModel = State(initialValue: BrowseViewModel(context: context))
    }

    public var body: some View {
        NavigationStack {
            Group {
                if viewModel.scoredRecipes.isEmpty {
                    ContentUnavailableView(
                        "No Recipes Yet",
                        systemImage: "fork.knife",
                        description: Text("Add items to your inventory to see recipe matches.")
                    )
                } else {
                    scrollContent
                }
            }
            .navigationTitle("Browse Recipes")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        viewModel.showGenerateSheet = true
                    } label: {
                        Image(systemName: "sparkles")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showFilterSheet = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showFilterSheet) {
                FilterSheet(
                    selectedCuisine: $viewModel.selectedCuisine,
                    selectedMealType: $viewModel.selectedMealType,
                    cuisines: viewModel.availableCuisines,
                    mealTypes: viewModel.availableMealTypes
                )
            }
            .sheet(isPresented: $viewModel.showGenerateSheet) {
                viewModel.loadAndScore()
            } content: {
                GenerateRecipeSheet(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadAndScore()
            }
            .alert("Error", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !viewModel.quickTripRecipes.isEmpty {
                    QuickTripCarousel(recipes: viewModel.quickTripRecipes)
                }

                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredRecipes, id: \.recipe.id) { scored in
                        NavigationLink {
                            RecipeDetailView(scoredRecipe: scored)
                        } label: {
                            recipeCard(scored)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func recipeCard(_ scored: ScoredRecipe) -> some View {
        HStack(spacing: 12) {
            if let imageName = scored.recipe.imageName,
               let uiImage = UIImage(named: imageName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 64, height: 64)
                    .clipShape(.rect(cornerRadius: 10))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(scored.recipe.cuisine.uppercased())
                    .font(.caption2.bold())
                    .tracking(1)
                    .foregroundStyle(Color(red: 0.26, green: 0.36, blue: 0.15))

                Text(scored.recipe.name)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(scored.recipe.mealType)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            matchCircle(percent: scored.matchPercent)
        }
        .padding()
        .background(.fill.quaternary, in: .rect(cornerRadius: 12))
    }

    private func matchCircle(percent: Double) -> some View {
        ZStack {
            Circle()
                .stroke(.fill.tertiary, lineWidth: 3)
            Circle()
                .trim(from: 0, to: percent / 100)
                .stroke(matchColor(percent), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(percent))%")
                .font(.caption2.bold())
        }
        .frame(width: 44, height: 44)
    }

    private func matchColor(_ percent: Double) -> Color {
        switch percent {
        case 80...100: .green
        case 50..<80: .orange
        default: .red
        }
    }
}
#endif
