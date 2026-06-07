import Foundation
import UIKit

/// Shared application-level dependencies resolved at launch.
enum AppEnvironment {
    /// Claude API-powered expense categorizer.
    /// Returns nil when ANTHROPIC_API_KEY is not set in the scheme environment.
    static let categorizer: ExpenseCategorizer? = {
        guard let key = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"],
              !key.isEmpty else { return nil }
        return ExpenseCategorizer(apiKey: key)
    }()

    /// Claude API-powered receipt data extractor.
    /// Returns nil when ANTHROPIC_API_KEY is not set in the scheme environment.
    static let extractor: ReceiptExtractor? = {
        guard let key = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"],
              !key.isEmpty else { return nil }
        return ReceiptExtractor(apiKey: key)
    }()

    /// True when the app is launched by UI tests with a mock image provider.
    static var useMockImageProvider: Bool {
        ProcessInfo.processInfo.arguments.contains("--use-mock-image-provider")
    }

    static func makeImageProvider() -> (any ImageProviding)? {
        guard useMockImageProvider else { return nil }
        return SyntheticReceiptProvider()
    }
}

/// Generates a receipt-like UIImage programmatically — no bundle dependency,
/// works in the Simulator, and produces deterministic text for OCR tests.
struct SyntheticReceiptProvider: ImageProviding {
    func provideImage() async throws -> UIImage {
        let size = CGSize(width: 400, height: 600)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: size))

            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 22, weight: .regular),
                .foregroundColor: UIColor.black,
            ]

            let lines = [
                "STARBUCKS COFFEE",
                "Date: 06/01/2026",
                "",
                "Americano          4.50",
                "Croissant          2.80",
                "",
                "Subtotal           7.30",
                "Tax                0.58",
                "Total              7.88",
            ]

            var y: CGFloat = 40
            for line in lines {
                line.draw(at: CGPoint(x: 30, y: y), withAttributes: attrs)
                y += 40
            }
        }
    }
}
