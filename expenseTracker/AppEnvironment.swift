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

    /// True when the app is launched by UI tests with a mock image provider.
    static var useMockImageProvider: Bool {
        ProcessInfo.processInfo.arguments.contains("--use-mock-image-provider")
    }

    static func makeImageProvider() -> (any ImageProviding)? {
        guard useMockImageProvider else { return nil }
        return BundledImageProvider(imageName: "TestReceipt")
    }
}

/// Loads a named image from the main bundle — used for Simulator/test runs.
struct BundledImageProvider: ImageProviding {
    let imageName: String

    func provideImage() async throws -> UIImage {
        guard let image = UIImage(named: imageName) else {
            throw ImageProviderError.sourceUnavailable
        }
        return image
    }
}
