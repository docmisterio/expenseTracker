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

        let orientation = await MainActor.run { CGImagePropertyOrientation(image.imageOrientation) }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: VisionOCRError.recognitionFailed(underlying: error))
                    return
                }

                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let recognized = Self.joinedText(from: observations)

                if recognized.isEmpty {
                    continuation.resume(throwing: VisionOCRError.noTextFound)
                } else {
                    continuation.resume(returning: recognized)
                }
            }

            request.recognitionLevel = self.recognitionLevel
            request.recognitionLanguages = self.languages
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: VisionOCRError.recognitionFailed(underlying: error))
            }
        }
    }

    // Groups observations that share the same vertical position into rows, then joins
    // each row left-to-right. This handles real-world two-column receipt layouts where
    // a label ("Total") and its amount ("$29.88") are wide apart but at the same Y.
    private static func joinedText(from observations: [VNRecognizedTextObservation]) -> String {
        guard !observations.isEmpty else { return "" }

        // Sort top-to-bottom. Vision Y=0 is bottom-left, so higher maxY = higher on page.
        let sorted = observations.sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }

        // Group observations whose bounding boxes overlap vertically into the same row.
        // We anchor each row to its first (topmost) observation and check overlap against it.
        var rows: [[VNRecognizedTextObservation]] = []
        for obs in sorted {
            if let idx = rows.lastIndex(where: { row in
                guard let anchor = row.first else { return false }
                return obs.boundingBox.minY < anchor.boundingBox.maxY &&
                       obs.boundingBox.maxY > anchor.boundingBox.minY
            }) {
                rows[idx].append(obs)
            } else {
                rows.append([obs])
            }
        }

        // Within each row sort left-to-right, join with a space; join rows with newlines.
        return rows
            .map { row in
                row.sorted { $0.boundingBox.minX < $1.boundingBox.minX }
                   .compactMap { $0.topCandidates(1).first?.string }
                   .joined(separator: " ")
            }
            .joined(separator: "\n")
    }
}
