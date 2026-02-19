#if os(iOS)
import SwiftUI
import CoreData

struct ValidationView: View {
    @State private var viewModel: ValidationViewModel
    @Environment(\.dismiss) private var dismiss
    let onDone: () -> Void

    init(items: [ScannedItem], context: NSManagedObjectContext, onDone: @escaping () -> Void) {
        _viewModel = State(initialValue: ValidationViewModel(items: items, context: context))
        self.onDone = onDone
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if viewModel.items.isEmpty {
                ContentUnavailableView(
                    "No Items",
                    systemImage: "cart",
                    description: Text("All items have been removed.")
                )
            } else {
                itemList
            }

            bottomBar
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

    private var header: some View {
        VStack(spacing: 4) {
            Text("\(viewModel.items.count) items found")
                .font(.headline)
            Text("Review and edit before adding to inventory")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var itemList: some View {
        List {
            ForEach(viewModel.items) { item in
                itemRow(item)
            }
            .onDelete { offsets in
                viewModel.removeItem(at: offsets)
            }
        }
    }

    private func itemRow(_ item: ScannedItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.name)
                    .font(.body)
                Spacer()
                if viewModel.isDuplicate(item) {
                    Text("Duplicate")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.orange.opacity(0.15), in: .capsule)
                }
            }

            HStack {
                Text("\(item.quantity.formatted()) \(item.unit)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(item.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.fill.tertiary, in: .capsule)
            }
        }
        .padding(.vertical, 2)
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            Divider()

            HStack(spacing: 16) {
                Button("Scan Another") {
                    onDone()
                }
                .buttonStyle(.bordered)

                Button("Add to Inventory") {
                    if viewModel.confirmAll() {
                        onDone()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.items.isEmpty)
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }
}
#endif
