import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class AddExpenseViewModel {

    var title: String = ""
    var amountText: String = ""
    var date: Date = .now
    var notes: String = ""
    var selectedCategory: Category? = nil

    var isProcessingOCR: Bool = false
    var ocrError: String? = nil
    var suggestedCategory: String? = nil

    private let store: ExpenseStore
    private let ocrService: any OCRService
    private let parser: ReceiptParser
    private let categorizer: ExpenseCategorizer?

    var amount: Decimal? { Decimal(string: amountText) }
    var canSave: Bool { !title.isEmpty && amount != nil }

    init(
        store: ExpenseStore,
        ocrService: any OCRService,
        parser: ReceiptParser? = nil,
        categorizer: ExpenseCategorizer? = nil
    ) {
        self.store = store
        self.ocrService = ocrService
        self.parser = parser ?? ReceiptParser()
        self.categorizer = categorizer
    }

    func processReceipt(from provider: any ImageProviding, availableCategories: [Category]) async {
        isProcessingOCR = true
        ocrError = nil

        defer { isProcessingOCR = false }

        do {
            let rawText = try await ocrService.recognizeText(from: provider)
            if let data = parser.parse(rawText) {
                applyReceiptData(data)

                if let categorizer {
                    let names = availableCategories.map(\.name)
                    if let suggestion = try? await categorizer.suggestCategory(for: data, availableCategories: names) {
                        suggestedCategory = suggestion
                        selectedCategory = availableCategories.first { $0.name == suggestion }
                    }
                }
            }
        } catch {
            ocrError = "Could not read receipt. Please enter details manually."
        }
    }

    @discardableResult
    func save() -> PersistentIdentifier? {
        guard let amount else { return nil }
        return store.addExpense(
            title: title,
            amount: amount,
            date: date,
            notes: notes,
            category: selectedCategory
        )
    }

    func reset() {
        title = ""
        amountText = ""
        date = .now
        notes = ""
        selectedCategory = nil
        isProcessingOCR = false
        ocrError = nil
        suggestedCategory = nil
    }

    private func applyReceiptData(_ data: ReceiptData) {
        if let merchant = data.merchantName, title.isEmpty {
            title = merchant
        }
        if let total = data.totalAmount, amountText.isEmpty {
            amountText = "\(total)"
        }
        if let txDate = data.transactionDate {
            date = txDate
        }
    }
}
