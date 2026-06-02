import Foundation
import SwiftData

@Model
final class Expense {
    var id: UUID
    var title: String
    var amount: Decimal
    var date: Date
    var notes: String
    var receiptImageData: Data?
    var rawOCRText: String?

    @Relationship(deleteRule: .nullify, inverse: \Category.expenses)
    var category: Category?

    init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        date: Date = .now,
        notes: String = "",
        receiptImageData: Data? = nil,
        rawOCRText: String? = nil,
        category: Category? = nil
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.notes = notes
        self.receiptImageData = receiptImageData
        self.rawOCRText = rawOCRText
        self.category = category
    }
}
