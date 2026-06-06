import SwiftUI
import VisionKit
import PhotosUI

struct ReceiptScannerView: View {

    let onImageProviderReady: @MainActor (any ImageProviding) -> Void
    /// Non-nil only when injected via launch argument (UI tests). Automatically
    /// loads the image and skips the camera, jumping straight to the confirm overlay.
    let mockProvider: (any ImageProviding)?

    @Environment(\.dismiss) private var dismiss
    @State private var capturedImage: UIImage? = nil
    @State private var photosItem: PhotosPickerItem? = nil
    @State private var showingPhotosPicker = false

    init(
        mockProvider: (any ImageProviding)? = nil,
        onImageProviderReady: @escaping @MainActor (any ImageProviding) -> Void
    ) {
        self.mockProvider = mockProvider
        self.onImageProviderReady = onImageProviderReady
    }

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
        .task {
            // When a mock provider is injected, load it immediately and jump to
            // the confirm overlay — the live camera path is never entered.
            guard let provider = mockProvider, capturedImage == nil else { return }
            capturedImage = try? await provider.provideImage()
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
