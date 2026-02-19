#if os(iOS)
import SwiftUI
import CoreData

public struct InventoryListView: View {
    @State private var viewModel: InventoryViewModel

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

    private var itemList: some View {
        List {
            ForEach(viewModel.groupedByCategory, id: \.0) { category, items in
                Section(category) {
                    ForEach(items) { item in
                        itemRow(item)
                    }
                    .onDelete { offsets in
                        viewModel.deleteItems(at: offsets, in: items)
                    }
                }
            }
        }
    }

    private func itemRow(_ item: InventoryItem) -> some View {
        Button {
            viewModel.editingItem = item
            viewModel.showAddSheet = true
        } label: {
            HStack {
                Text(item.name)
                    .foregroundStyle(.primary)
                Spacer()
                Text("\(item.quantity.formatted()) \(item.unit)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.fill.tertiary, in: .capsule)
            }
        }
    }
}
#endif
