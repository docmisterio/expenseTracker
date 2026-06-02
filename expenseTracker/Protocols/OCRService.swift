import Foundation

/// Abstracts the Vision OCR pipeline.
/// VisionOCRService is the live actor conformer; MockOCRService is the test conformer.
public protocol OCRService: Sendable {
    func recognizeText(from provider: any ImageProviding) async throws -> String
}

public enum VisionOCRError: Error, Sendable {
    case recognitionFailed(underlying: Error)
    case noTextFound
    case imageUnavailable
}
