#if os(iOS)
import SwiftUI

struct AddItemView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: InventoryViewModel
    let editingItem: InventoryItem?

    @State private var name: String = ""
    @State private var quantity: Double = 1.0
    @State private var unit: String = "count"
    @State private var category: String = "Other"

    static let units = ["count", "oz", "lb", "cup", "gallon", "tsp", "tbsp", "g", "ml"]
    static let categories = ["Dairy", "Produce", "Meat", "Pantry", "Frozen", "Beverages", "Other"]

    var isEditing: Bool { editingItem != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)

                    HStack {
                        Text("Quantity")
                        Spacer()
                        TextField("Qty", value: $quantity, format: .number)
                            .keyboardType(.decimalPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                        Stepper("", value: $quantity, in: 0.25...999, step: 0.25)
                            .labelsHidden()
                    }

                    Picker("Unit", selection: $unit) {
                        ForEach(Self.units, id: \.self) { Text($0) }
                    }
                }

                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(Self.categories, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle(isEditing ? "Edit Item" : "Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let item = editingItem {
                    name = item.name
                    quantity = item.quantity
                    unit = item.unit
                    category = item.category
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let item = editingItem {
            viewModel.updateItem(item, name: trimmedName, quantity: quantity, unit: unit, category: category)
        } else {
            viewModel.addItem(name: trimmedName, quantity: quantity, unit: unit, category: category)
        }
    }
}
#endif
