import Vision
import UIKit

/// Thread-safe Vision OCR wrapper.
/// Creates a fresh VNRecognizeTextRequest per call — no re-entrancy concerns.
actor VisionOCRService: OCRService {

    private let recognitionLevel: VNRequestTextRecognitionLevel
    private let languages: [String]

    init(
        recognitionLevel: VNRequestTextRecognitionLevel = .accurate,
        languages: [String] = ["en-US"]
    ) {
        self.recognitionLevel = recognitionLevel
        self.languages = languages
    }

    func recognizeText(from provider: any ImageProviding) async throws -> String {
        let image: UIImage
        do {
            image = try await provider.provideImage()
        } catch {
            throw VisionOCRError.imageUnavailable
        }

        guard let cgImage = image.cgImage else {
            throw VisionOCRError.imageUnavailable
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: VisionOCRError.recognitionFailed(underlying: error))
                    return
                }

                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let recognized = observations
                    .compactMap { $0.topCandidates(1).first?.string }
                    .joined(separator: "\n")

                if recognized.isEmpty {
                    continuation.resume(throwing: VisionOCRError.noTextFound)
                } else {
                    continuation.resume(returning: recognized)
                }
            }

            request.recognitionLevel = self.recognitionLevel
            request.recognitionLanguages = self.languages
            request.usesLanguageCorrection = true

            let orientation = CGImagePropertyOrientation(image.imageOrientation)
            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: VisionOCRError.recognitionFailed(underlying: error))
            }
        }
    }
}
