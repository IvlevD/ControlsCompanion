import Vision
import UIKit

enum PrintOCRService {

    /// Runs once per captured print; results are cached by the caller so this
    /// never needs to re-run on reopen. Recognition runs off the main actor
    /// since VNImageRequestHandler.perform is a blocking, synchronous call.
    static func recognizeText(in image: UIImage) async -> [OCRTextResult] {
        guard let cgImage = image.cgImage else { return [] }

        return await Task.detached(priority: .userInitiated) {
            await withCheckedContinuation { continuation in
                let request = VNRecognizeTextRequest { request, _ in
                    guard let observations = request.results as? [VNRecognizedTextObservation] else {
                        continuation.resume(returning: [])
                        return
                    }
                    let results = observations.compactMap { observation -> OCRTextResult? in
                        guard let candidate = observation.topCandidates(1).first else { return nil }
                        return OCRTextResult(
                            text: candidate.string,
                            boundingBox: NormalizedRect.fromVisionBoundingBox(observation.boundingBox),
                            confidence: candidate.confidence
                        )
                    }
                    continuation.resume(returning: results)
                }
                // Wire/terminal tags are alphanumeric codes, not natural-language
                // words — language correction actively hurts accuracy here.
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = false

                let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(returning: [])
                }
            }
        }.value
    }
}
