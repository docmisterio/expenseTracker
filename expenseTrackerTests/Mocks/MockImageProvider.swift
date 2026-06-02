import UIKit
@testable import expenseTracker

/// Satisfies ImageProviding in tests without requiring camera access.
/// Loads TestReceipt from the test bundle; falls back to a generated solid-color image.
struct MockImageProvider: ImageProviding {

    let image: UIImage

    /// Loads a named image from the test bundle.
    static func fromBundle(named name: String = "TestReceipt") -> MockImageProvider {
        let bundle = Bundle(for: MockImageProviderAnchor.self)
        if let image = UIImage(named: name, in: bundle, compatibleWith: nil) {
            return MockImageProvider(image: image)
        }
        // Generate a minimal white image so tests don't fail on missing asset
        let fallback = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return MockImageProvider(image: fallback)
    }

    func provideImage() async throws -> UIImage { image }
}

// Anchor class for bundle lookup
private final class MockImageProviderAnchor {}
