#if os(iOS)
import SwiftUI

struct FilterSheet: View {
    @Binding var selectedCuisine: String
    @Binding var selectedMealType: String
    let cuisines: [String]
    let mealTypes: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Cuisine") {
                    Picker("Cuisine", selection: $selectedCuisine) {
                        Text("All").tag("")
                        ForEach(cuisines, id: \.self) { cuisine in
                            Text(cuisine).tag(cuisine)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Meal Type") {
                    Picker("Meal Type", selection: $selectedMealType) {
                        Text("All").tag("")
                        ForEach(mealTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    Button("Reset Filters") {
                        selectedCuisine = ""
                        selectedMealType = ""
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Filter Recipes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
#endif
