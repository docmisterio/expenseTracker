import SwiftUI
import VisionKit
import UIKit

/// UIViewControllerRepresentable bridge for DataScannerViewController.
/// Only available on devices that support the scanner — always check DataScannerViewController.isSupported.
@available(iOS 16.0, *)
struct DataScannerRepresentable: UIViewControllerRepresentable {

    let onImageCaptured: (UIImage) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .accurate,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImageCaptured: onImageCaptured)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate, @unchecked Sendable {
        let onImageCaptured: (UIImage) -> Void

        init(onImageCaptured: @escaping (UIImage) -> Void) {
            self.onImageCaptured = onImageCaptured
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard let image = captureSnapshot(from: dataScanner) else { return }
            // DataScannerViewControllerDelegate is always called on the main thread
            onImageCaptured(image)
        }

        private func captureSnapshot(from viewController: DataScannerViewController) -> UIImage? {
            let renderer = UIGraphicsImageRenderer(bounds: viewController.view.bounds)
            return renderer.image { _ in
                viewController.view.drawHierarchy(in: viewController.view.bounds, afterScreenUpdates: true)
            }
        }
    }
}
