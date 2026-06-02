import UIKit

/// Abstracts any source of UIImage for the OCR pipeline.
/// Sendable — implementations cross actor isolation boundaries.
public protocol ImageProviding: Sendable {
    func provideImage() async throws -> UIImage
}

public enum ImageProviderError: Error, Sendable {
    case permissionDenied
    case noImageSelected
    case sourceUnavailable
}
