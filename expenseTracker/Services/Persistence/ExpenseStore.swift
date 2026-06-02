import Foundation
import SwiftData

/// Thin SwiftData CRUD layer.
/// All methods are @MainActor — ModelContext is bound to the main thread.
/// Never pass @Model instances across actor boundaries; return PersistentIdentifier instead.
@MainActor
final class ExpenseStore {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Expenses

    @discardableResult
    func addExpense(
        title: String,
        amount: Decimal,
        date: Date = .now,
        notes: String = "",
        receiptImageData: Data? = nil,
        rawOCRText: String? = nil,
        category: Category? = nil
    ) -> PersistentIdentifier {
        let expense = Expense(
            title: title,
            amount: amount,
            date: date,
            notes: notes,
            receiptImageData: receiptImageData,
            rawOCRText: rawOCRText,
            category: category
        )
        context.insert(expense)
        try? context.save()
        return expense.persistentModelID
    }

    func updateExpense(
        id: PersistentIdentifier,
        title: String? = nil,
        amount: Decimal? = nil,
        date: Date? = nil,
        notes: String? = nil,
        category: Category? = nil
    ) {
        guard let expense = context.model(for: id) as? Expense else { return }
        if let title { expense.title = title }
        if let amount { expense.amount = amount }
        if let date { expense.date = date }
        if let notes { expense.notes = notes }
        if let category { expense.category = category }
        try? context.save()
    }

    func deleteExpense(id: PersistentIdentifier) {
        guard let expense = context.model(for: id) as? Expense else { return }
        context.delete(expense)
        try? context.save()
    }

    // MARK: - Categories

    func seedDefaultCategories() {
        let existing = (try? context.fetch(FetchDescriptor<Category>())) ?? []
        guard existing.isEmpty else { return }
        for defaults in Category.defaults {
            context.insert(Category(
                name: defaults.name,
                colorHex: defaults.colorHex,
                symbolName: defaults.symbolName
            ))
        }
        try? context.save()
    }

    func category(named name: String) -> Category? {
        var descriptor = FetchDescriptor<Category>(
            predicate: #Predicate { $0.name == name }
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }
}
