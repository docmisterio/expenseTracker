import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class ExpenseDetailViewModel {

    var isEditing: Bool = false
    var editTitle: String = ""
    var editAmountText: String = ""
    var editDate: Date = .now
    var editNotes: String = ""
    var editCategory: Category? = nil

    private let store: ExpenseStore

    init(store: ExpenseStore) {
        self.store = store
    }

    func beginEditing(expense: Expense) {
        editTitle = expense.title
        editAmountText = "\(expense.amount)"
        editDate = expense.date
        editNotes = expense.notes
        editCategory = expense.category
        isEditing = true
    }

    func saveEdits(to expense: Expense) {
        guard let amount = Decimal(string: editAmountText) else { return }
        store.updateExpense(
            id: expense.persistentModelID,
            title: editTitle,
            amount: amount,
            date: editDate,
            notes: editNotes,
            category: editCategory
        )
        isEditing = false
    }

    func cancelEditing() {
        isEditing = false
    }

    func delete(expense: Expense) {
        store.deleteExpense(id: expense.persistentModelID)
    }
}
