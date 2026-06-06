import Testing
import UIKit
@testable import expenseTracker

@Suite("VisionOCRService")
struct VisionOCRServiceTests {

    @Test("MockOCRService returns configured fixture text")
    func mockReturnsFixture() async throws {
        let mock = MockOCRService(returning: "STARBUCKS\nTotal 4.50")
        let provider = MockImageProvider.fromBundle()
        let text = try await mock.recognizeText(from: provider)
        #expect(text == "STARBUCKS\nTotal 4.50")
    }

    @Test("MockOCRService propagates configured error")
    func mockPropagatesError() async {
        let mock = MockOCRService(throwing: .noTextFound)
        let provider = MockImageProvider.fromBundle()
        await #expect(throws: VisionOCRError.noTextFound) {
            _ = try await mock.recognizeText(from: provider)
        }
    }

    @Test("MockImageProvider returns its configured image")
    func mockImageProviderReturnsImage() async throws {
        let image = UIImage(systemName: "star")!
        let provider = MockImageProvider(image: image)
        let returned = try await provider.provideImage()
        #expect(returned === image)
    }

    // This test exercises the real VisionOCRService against a synthetic image.
    // It will produce noTextFound on a blank image, which is the expected outcome.
    @Test("VisionOCRService throws noTextFound for blank image")
    func realServiceBlankImage() async {
        let service = await VisionOCRService()
        let blankImage = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 10)).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        }
        let provider = MockImageProvider(image: blankImage)
        await #expect(throws: VisionOCRError.noTextFound) {
            _ = try await service.recognizeText(from: provider)
        }
    }
}
