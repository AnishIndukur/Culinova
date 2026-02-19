#if os(iOS)
import SwiftUI
import PhotosUI
import CoreData

public struct ScanView: View {
    @State private var viewModel: ScanViewModel
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var llmAvailable = true
    private let context: NSManagedObjectContext

    public init(context: NSManagedObjectContext) {
        self.context = context
        _viewModel = State(initialValue: ScanViewModel())
    }

    public var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .capturing:
                    idleView
                case .processing:
                    ProcessingView { viewModel.reset() }
                case .validating(let items):
                    ValidationView(
                        items: items,
                        context: context,
                        onDone: { viewModel.reset() }
                    )
                case .error(let message):
                    errorView(message)
                }
            }
            .navigationTitle("Scan Receipt")
            .task {
                llmAvailable = await viewModel.isLLMAvailable
            }
        }
    }

    private var idleView: some View {
        VStack(spacing: 24) {
            if !llmAvailable {
                ContentUnavailableView {
                    Label("Apple Intelligence Required", systemImage: "brain")
                } description: {
                    Text("Receipt scanning requires Apple Intelligence. Enable it in Settings > Apple Intelligence & Siri.")
                } actions: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        Link("Open Settings", destination: url)
                    }
                }
            } else {
                Spacer()

                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 80))
                    .foregroundStyle(.secondary)

                Text("Scan a Grocery Receipt")
                    .font(.title2.bold())

                Text("Take a photo or choose one from your library and we'll extract the items automatically.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                VStack(spacing: 12) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Take Photo", systemImage: "camera")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.tint, in: .rect(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("Choose from Library", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                            .foregroundStyle(.primary)
                    }
                    .onChange(of: selectedPhotoItem) { _, newItem in
                        guard let newItem else { return }
                        Task {
                            if let data = try? await newItem.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                await viewModel.processImage(image)
                            }
                        }
                    }
                }
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in
                Task {
                    await viewModel.processImage(image)
                }
            }
            .ignoresSafeArea()
        }
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Scanning Failed", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Try Again") {
                viewModel.reset()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
#endif
