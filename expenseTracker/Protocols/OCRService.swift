import Foundation

/// Abstracts the Vision OCR pipeline.
/// VisionOCRService is the live actor conformer; MockOCRService is the test conformer.
public protocol OCRService: Sendable {
    func recognizeText(from provider: any ImageProviding) async throws -> String
}

public enum VisionOCRError: Error, Sendable, Equatable {
    case recognitionFailed(underlying: Error)
    case noTextFound
    case imageUnavailable

    public static func == (lhs: VisionOCRError, rhs: VisionOCRError) -> Bool {
        switch (lhs, rhs) {
        case (.noTextFound, .noTextFound), (.imageUnavailable, .imageUnavailable):
            return true
        case (.recognitionFailed(let l), .recognitionFailed(let r)):
            return l.localizedDescription == r.localizedDescription
        default:
            return false
        }
    }
}
