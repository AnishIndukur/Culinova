#if os(iOS)
import SwiftUI
import UIKit

public enum ScanState: Sendable {
    case idle
    case capturing
    case processing
    case validating([ScannedItem])
    case error(String)
}

@MainActor @Observable
public final class ScanViewModel {
    public var state: ScanState = .idle
    public var selectedImage: UIImage?

    private let visionService = VisionService()
    private let llmService: any LLMServiceProtocol

    public init(llmService: any LLMServiceProtocol = LLMService()) {
        self.llmService = llmService
    }

    public var isLLMAvailable: Bool {
        get async {
            await llmService.isAvailable
        }
    }

    public func processImage(_ image: UIImage) async {
        selectedImage = image
        state = .processing

        do {
            let ocrText = try await visionService.recognizeText(in: image)

            guard !ocrText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                state = .error("No text found in the image. Please try a clearer photo of your receipt.")
                return
            }

            let items = try await llmService.parseReceipt(ocrText: ocrText)

            if items.isEmpty {
                state = .error("No grocery items could be identified. Please try a different receipt photo.")
            } else {
                state = .validating(items)
            }
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    public func reset() {
        state = .idle
        selectedImage = nil
    }
}
#endif
