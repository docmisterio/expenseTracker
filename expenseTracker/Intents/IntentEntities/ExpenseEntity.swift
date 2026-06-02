import AppIntents
import SwiftData
import Foundation

struct ExpenseEntity: AppEntity {

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Expense"
    static var defaultQuery = ExpenseEntityQuery()

    let id: UUID
    let title: String
    let amount: Decimal
    let date: Date

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title) — \(amount.currencyString())")
    }

    init(id: UUID, title: String, amount: Decimal, date: Date) {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
    }

    init(expense: Expense) {
        self.id = expense.id
        self.title = expense.title
        self.amount = expense.amount
        self.date = expense.date
    }
}

struct ExpenseEntityQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [ExpenseEntity] {
        // Resolved via main context at query time
        []
    }
}
