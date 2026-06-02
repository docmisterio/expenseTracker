import Foundation

/// Value type produced by ReceiptParser from raw OCR text.
/// Sendable — crosses the actor boundary from VisionOCRService → @MainActor ViewModels.
public struct ReceiptData: Equatable, Sendable {
    public let merchantName: String?
    public let totalAmount: Decimal?
    public let transactionDate: Date?
    public let lineItems: [LineItem]
    public let rawText: String

    public struct LineItem: Equatable, Sendable {
        public let description: String
        public let amount: Decimal
    }

    public init(
        merchantName: String? = nil,
        totalAmount: Decimal? = nil,
        transactionDate: Date? = nil,
        lineItems: [LineItem] = [],
        rawText: String
    ) {
        self.merchantName = merchantName
        self.totalAmount = totalAmount
        self.transactionDate = transactionDate
        self.lineItems = lineItems
        self.rawText = rawText
    }
}
