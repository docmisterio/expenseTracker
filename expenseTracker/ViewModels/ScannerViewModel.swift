import Foundation
import Observation

@Observable
@MainActor
final class ScannerViewModel {

    var scannedImage: (any ImageProviding)? = nil
    var rawOCRText: String? = nil
    var isScanning: Bool = false
    var error: String? = nil

    private let imageProvider: (any ImageProviding)?

    /// `imageProvider` is non-nil only when injected via launch argument (UI tests / Simulator mode).
    init(imageProvider: (any ImageProviding)? = nil) {
        self.imageProvider = imageProvider
    }

    func useMockProvider() -> Bool {
        imageProvider != nil
    }

    func mockProvider() -> (any ImageProviding)? {
        imageProvider
    }

    func clearScan() {
        scannedImage = nil
        rawOCRText = nil
        error = nil
    }
}
