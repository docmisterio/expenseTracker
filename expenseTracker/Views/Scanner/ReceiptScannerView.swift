import SwiftUI
import AVFoundation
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
    @State private var shouldCapture = false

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
                } else if Self.cameraAvailable {
                    liveCamera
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
            guard let provider = mockProvider, capturedImage == nil else { return }
            capturedImage = try? await provider.provideImage()
        }
    }

    private var liveCamera: some View {
        ZStack(alignment: .bottom) {
            CameraRepresentable(shouldCapture: $shouldCapture) { image in
                capturedImage = image
            }
            .ignoresSafeArea(edges: .bottom)

            shutterButton
                .padding(.bottom, 44)
        }
    }

    private var shutterButton: some View {
        Button {
            shouldCapture = true
        } label: {
            ZStack {
                Circle()
                    .strokeBorder(.white, lineWidth: 4)
                    .frame(width: 72, height: 72)
                Circle()
                    .fill(.white)
                    .frame(width: 60, height: 60)
            }
        }
        .shadow(color: .black.opacity(0.4), radius: 4)
        .accessibilityLabel("Capture receipt")
        .accessibilityIdentifier("ET.Scanner.CaptureButton")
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

    private static var cameraAvailable: Bool {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil
    }
}

/// Simple ImageProviding wrapper around a pre-captured UIImage.
struct StaticImageProvider: ImageProviding {
    let image: UIImage
    func provideImage() async throws -> UIImage { image }
}
