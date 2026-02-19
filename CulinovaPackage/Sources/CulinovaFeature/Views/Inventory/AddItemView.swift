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
    @State private var storageLocation: String = "Fridge"
    @State private var expiryDate: Date = Date().addingTimeInterval(7 * 86400)
    @State private var hasExpiry: Bool = true

    static let units = ["count", "oz", "lb", "cup", "gallon", "tsp", "tbsp", "g", "ml"]
    static let categories = ["Dairy", "Produce", "Meat", "Pantry", "Frozen", "Beverages", "Other"]
    static let storageLocations = ["Fridge", "Freezer", "Pantry", "Counter"]

    var isEditing: Bool { editingItem != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)
                        .onChange(of: name) { _, newValue in
                            if !isEditing {
                                autoEstimate(name: newValue, category: category)
                            }
                        }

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
                    .onChange(of: category) { _, newValue in
                        if !isEditing {
                            autoEstimate(name: name, category: newValue)
                        }
                    }
                }

                Section("Storage") {
                    Picker("Location", selection: $storageLocation) {
                        ForEach(Self.storageLocations, id: \.self) { location in
                            Label(location, systemImage: storageIcon(location))
                                .tag(location)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: storageLocation) { _, newValue in
                        if !isEditing, !name.isEmpty {
                            let storage = StorageLocation(rawValue: newValue) ?? .fridge
                            let estimate = ShelfLifeDefaults.estimate(name: name, category: category, storage: storage)
                            expiryDate = Calendar.current.date(byAdding: .day, value: estimate.days, to: Date()) ?? Date()
                        }
                    }
                }

                Section("Expiration") {
                    Toggle("Track expiry", isOn: $hasExpiry)

                    if hasExpiry {
                        DatePicker("Expires", selection: $expiryDate, displayedComponents: .date)

                        if let days = daysFromNow(expiryDate) {
                            HStack {
                                Image(systemName: expiryIcon(days))
                                    .foregroundStyle(expiryIconColor(days))
                                Text(expiryLabel(days))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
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
                    storageLocation = item.storageLocation
                    if let expiry = item.expiryDate {
                        hasExpiry = true
                        expiryDate = expiry
                    } else {
                        hasExpiry = false
                    }
                }
            }
        }
    }

    // MARK: - Auto Estimate

    private func autoEstimate(name: String, category: String) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let estimate = ShelfLifeDefaults.estimate(name: name, category: category)
        storageLocation = estimate.storage.rawValue
        expiryDate = Calendar.current.date(byAdding: .day, value: estimate.days, to: Date()) ?? Date()
        hasExpiry = true
    }

    // MARK: - Save

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        let expiry: Date? = hasExpiry ? expiryDate : nil

        if let item = editingItem {
            viewModel.updateItem(item, name: trimmedName, quantity: quantity, unit: unit, category: category, storageLocation: storageLocation, expiryDate: expiry)
        } else {
            viewModel.addItem(name: trimmedName, quantity: quantity, unit: unit, category: category, storageLocation: storageLocation, expiryDate: expiry)
        }
    }

    // MARK: - Helpers

    private func daysFromNow(_ date: Date) -> Int? {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: date)).day
    }

    private func expiryLabel(_ days: Int) -> String {
        if days < 0 { return "Already expired (\(abs(days)) days ago)" }
        if days == 0 { return "Expires today" }
        if days == 1 { return "Expires tomorrow" }
        return "Expires in \(days) days"
    }

    private func expiryIcon(_ days: Int) -> String {
        if days < 0 { return "exclamationmark.triangle.fill" }
        if days <= 3 { return "clock.badge.exclamationmark" }
        return "clock"
    }

    private func expiryIconColor(_ days: Int) -> Color {
        if days < 0 { return .red }
        if days <= 2 { return .orange }
        if days <= 5 { return .yellow }
        return .green
    }

    private func storageIcon(_ location: String) -> String {
        switch location {
        case "Fridge":  return "refrigerator"
        case "Freezer": return "snowflake"
        case "Pantry":  return "cabinet"
        case "Counter": return "table.furniture"
        default:        return "questionmark"
        }
    }
}
#endif
