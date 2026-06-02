import Foundation
@testable import expenseTracker

/// Satisfies OCRService in tests by returning a configurable fixture string.
struct MockOCRService: OCRService {

    var result: Result<String, VisionOCRError>

    init(returning text: String) {
        self.result = .success(text)
    }

    init(throwing error: VisionOCRError) {
        self.result = .failure(error)
    }

    func recognizeText(from provider: any ImageProviding) async throws -> String {
        switch result {
        case .success(let text): return text
        case .failure(let error): throw error
        }
    }
}
