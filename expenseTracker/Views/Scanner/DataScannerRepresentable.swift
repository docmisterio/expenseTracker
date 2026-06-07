// DataScannerViewController was evaluated for live receipt capture but
// DataScannerViewController.capturePhoto() fails with AVFoundationErrorDomain -11800
// on real devices when text recognition is active. The active implementation
// uses CameraRepresentable (AVCaptureSession + AVCapturePhotoOutput) instead.
