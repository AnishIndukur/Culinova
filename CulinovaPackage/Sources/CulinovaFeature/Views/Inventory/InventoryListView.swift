#if os(iOS)
import SwiftUI
import CoreData

public struct InventoryListView: View {
    @State private var viewModel: InventoryViewModel
    private let accentGreen = Color(red: 0.26, green: 0.36, blue: 0.15)

    public init(context: NSManagedObjectContext) {
        _viewModel = State(initialValue: InventoryViewModel(context: context))
    }

    public var body: some View {
        NavigationStack {
            Group {
                if viewModel.filteredItems.isEmpty && viewModel.searchText.isEmpty {
                    ContentUnavailableView(
                        "No Items Yet",
                        systemImage: "cart",
                        description: Text("Scan a receipt or tap + to add items manually.")
                    )
                } else if viewModel.filteredItems.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                } else {
                    itemList
                }
            }
            .navigationTitle("Inventory")
            .searchable(text: $viewModel.searchText, prompt: "Search items")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.editingItem = nil
                        viewModel.showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                AddItemView(viewModel: viewModel, editingItem: viewModel.editingItem)
            }
            .alert("Error", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onAppear {
                viewModel.loadItems()
            }
        }
    }

    // MARK: - Item List

    private var itemList: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Expired section
                if !viewModel.expiredItems.isEmpty {
                    itemSection(title: "Expired", items: viewModel.expiredItems, tintColor: .red)
                }

                // Expiring soon section
                if !viewModel.expiringSoonItems.isEmpty {
                    itemSection(title: "Expiring Soon", items: viewModel.expiringSoonItems, tintColor: .orange)
                }

                // Other items
                if !viewModel.okItems.isEmpty {
                    itemSection(title: "All Items", items: viewModel.okItems, tintColor: accentGreen)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private func itemSection(title: String, items: [InventoryItem], tintColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.title3.bold())
                Text("\(items.count)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(tintColor, in: .capsule)
            }

            ForEach(items) { item in
                itemCard(item)
            }
        }
    }

    // MARK: - Item Card

    private func itemCard(_ item: InventoryItem) -> some View {
        Button {
            viewModel.editingItem = item
            viewModel.showAddSheet = true
        } label: {
            HStack(spacing: 12) {
                // Category icon
                categoryIcon(item.category)

                // Item info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        Label(item.storageLocation, systemImage: storageIcon(item.storageLocation))
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("·")
                            .foregroundStyle(.tertiary)

                        Text("\(item.quantity.formatted()) \(item.unit)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                // Expiry badge
                expiryBadge(item)
            }
            .padding(12)
            .background(.fill.quaternary, in: .rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation {
                    viewModel.deleteItem(item)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                withAnimation {
                    viewModel.deleteItem(item)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Expiry Badge

    private func expiryBadge(_ item: InventoryItem) -> some View {
        Group {
            if let text = item.expiryDisplayText {
                Text(text)
                    .font(.caption.bold())
                    .foregroundStyle(expiryColor(item.expiryStatus))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(expiryColor(item.expiryStatus).opacity(0.12), in: .capsule)
            } else {
                Text("No expiry")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func expiryColor(_ status: ExpiryStatus) -> Color {
        switch status {
        case .expired:  return .red
        case .critical: return .orange
        case .warning:  return .yellow
        case .good:     return accentGreen
        case .fresh:    return accentGreen
        case .unknown:  return .secondary
        }
    }

    // MARK: - Icons

    private func categoryIcon(_ category: String) -> some View {
        let (icon, color) = categoryIconData(category)
        return Image(systemName: icon)
            .font(.title3)
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(color, in: .rect(cornerRadius: 10))
    }

    private func categoryIconData(_ category: String) -> (String, Color) {
        switch category {
        case "Produce":     return ("leaf", .green)
        case "Dairy":       return ("cup.and.saucer", .blue)
        case "Meat":        return ("fish", .red)
        case "Pantry":      return ("cabinet", .brown)
        case "Frozen":      return ("snowflake", .cyan)
        case "Beverages":   return ("waterbottle", .purple)
        default:            return ("bag", .gray)
        }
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
