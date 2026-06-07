import SwiftUI
import AVFoundation

struct CameraRepresentable: UIViewControllerRepresentable {

    @Binding var shouldCapture: Bool
    let onImageCaptured: (UIImage) -> Void

    func makeUIViewController(context: Context) -> ReceiptCameraViewController {
        let vc = ReceiptCameraViewController()
        vc.onImageCaptured = onImageCaptured
        return vc
    }

    func updateUIViewController(_ uiViewController: ReceiptCameraViewController, context: Context) {
        guard shouldCapture else { return }
        shouldCapture = false
        uiViewController.capturePhoto()
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator: NSObject {}
}

// MARK: -

final class ReceiptCameraViewController: UIViewController {

    var onImageCaptured: ((UIImage) -> Void)?

    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.expensetracker.camera.session")
    private var previewLayer: AVCaptureVideoPreviewLayer!

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupPreviewLayer()
        addTapToFocusGesture()
        addSessionObservers()
        sessionQueue.async { [weak self] in self?.configureSession() }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        sessionQueue.async { [weak self] in
            guard let self, !self.session.isRunning else { return }
            self.session.startRunning()
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sessionQueue.async { [weak self] in self?.session.stopRunning() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer.frame = view.bounds
    }

    // MARK: Capture

    /// Called from the main thread via CameraRepresentable.updateUIViewController.
    func capturePhoto() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            let settings = AVCapturePhotoSettings()
            if self.photoOutput.supportedFlashModes.contains(.auto) {
                settings.flashMode = .auto
            }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    // MARK: Setup

    private func setupPreviewLayer() {
        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.bounds
        view.layer.addSublayer(previewLayer)
    }

    private func configureSession() {
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard
            let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)

        // Configure focus/exposure AFTER adding the input — the device must be
        // attached to the session before lockForConfiguration() is meaningful.
        configureDeviceForDocumentScanning(device)

        guard session.canAddOutput(photoOutput) else {
            session.commitConfiguration()
            return
        }
        session.addOutput(photoOutput)
        session.commitConfiguration()
    }

    private func configureDeviceForDocumentScanning(_ device: AVCaptureDevice) {
        do {
            try device.lockForConfiguration()
        } catch { return }
        defer { device.unlockForConfiguration() }

        // Continuous AF so the camera keeps hunting for focus while the user
        // positions the receipt.
        if device.isFocusModeSupported(.continuousAutoFocus) {
            device.focusMode = .continuousAutoFocus
        }
        // Restrict to near objects so the camera prefers the receipt over
        // whatever is in the background. Without this it can lock on a distant
        // surface and never refocus on the paper in front of it.
        if device.isAutoFocusRangeRestrictionSupported {
            device.autoFocusRangeRestriction = .near
        }
        if device.isExposureModeSupported(.continuousAutoExposure) {
            device.exposureMode = .continuousAutoExposure
        }
        if device.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
            device.whiteBalanceMode = .continuousAutoWhiteBalance
        }
    }

    // MARK: Tap-to-focus

    private func addTapToFocusGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTapToFocus(_:)))
        view.addGestureRecognizer(tap)
    }

    @objc private func handleTapToFocus(_ gesture: UITapGestureRecognizer) {
        let layerPoint = gesture.location(in: view)
        let devicePoint = previewLayer.captureDevicePointConverted(fromLayerPoint: layerPoint)

        sessionQueue.async { [weak self] in
            guard let self,
                  let device = (self.session.inputs.first as? AVCaptureDeviceInput)?.device
            else { return }

            do { try device.lockForConfiguration() } catch { return }
            defer { device.unlockForConfiguration() }

            if device.isFocusPointOfInterestSupported && device.isFocusModeSupported(.autoFocus) {
                device.focusPointOfInterest = devicePoint
                // Single autoFocus at the tapped point, then return to continuous.
                device.focusMode = .autoFocus
            }
            if device.isExposurePointOfInterestSupported && device.isExposureModeSupported(.autoExpose) {
                device.exposurePointOfInterest = devicePoint
                device.exposureMode = .autoExpose
            }
        }
    }

    // MARK: Session observers

    private func addSessionObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSessionRuntimeError(_:)),
            name: .AVCaptureSessionRuntimeError,
            object: session
        )
    }

    @objc private func handleSessionRuntimeError(_ notification: Notification) {
        // AVMediaServicesWereReset is the one recoverable runtime error;
        // restart the session automatically when it occurs.
        guard
            let error = notification.userInfo?[AVCaptureSessionErrorKey] as? AVError,
            error.code == .mediaServicesWereReset
        else { return }
        sessionQueue.async { [weak self] in self?.session.startRunning() }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension ReceiptCameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard
            error == nil,
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else { return }

        DispatchQueue.main.async { [weak self] in
            self?.onImageCaptured?(image)
        }
    }
}
