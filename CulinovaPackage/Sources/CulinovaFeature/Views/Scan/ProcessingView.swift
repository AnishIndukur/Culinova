#if os(iOS)
import SwiftUI

struct ProcessingView: View {
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)

            Text("Analyzing your receipt...")
                .font(.title3)
                .foregroundStyle(.secondary)

            Text("Using AI to extract grocery items")
                .font(.subheadline)
                .foregroundStyle(.tertiary)

            Spacer()

            Button("Cancel", role: .cancel) {
                onCancel()
            }
            .padding(.bottom, 32)
        }
    }
}
#endif
