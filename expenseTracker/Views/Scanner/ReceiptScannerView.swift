import SwiftUI
import VisionKit
import PhotosUI

struct ReceiptScannerView: View {

    let onImageProviderReady: @MainActor (any ImageProviding) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var capturedImage: UIImage? = nil
    @State private var photosItem: PhotosPickerItem? = nil
    @State private var showingPhotosPicker = false

    var body: some View {
        NavigationStack {
            Group {
                if let image = capturedImage {
                    ScanConfirmOverlay(
                        image: image,
                        onConfirm: {
                            onImageProviderReady(StaticImageProvider(image: image))
                        },
                        onRetake: { capturedImage = nil }
                    )
                } else if DataScannerViewController.isSupported {
                    liveScanner
                } else {
                    simulatorFallback
                }
            }
            .navigationTitle("Scan Receipt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("ET.Scanner.CancelButton")
                }
            }
        }
        .photosPicker(isPresented: $showingPhotosPicker, selection: $photosItem, matching: .images)
        .onChange(of: photosItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    capturedImage = image
                }
            }
        }
    }

    @available(iOS 16.0, *)
    private var liveScanner: some View {
        DataScannerRepresentable { image in
            capturedImage = image
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private var simulatorFallback: some View {
        VStack(spacing: 20) {
            Image(systemName: "camera.slash")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Camera not available in Simulator")
                .font(.headline)
            Text("Choose a receipt image from your photo library.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Choose Photo") { showingPhotosPicker = true }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

/// Simple ImageProviding wrapper around a pre-captured UIImage.
struct StaticImageProvider: ImageProviding {
    let image: UIImage
    func provideImage() async throws -> UIImage { image }
}
