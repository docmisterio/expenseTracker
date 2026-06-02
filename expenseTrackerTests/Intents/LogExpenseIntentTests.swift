import Testing
import SwiftData
import Foundation
@testable import expenseTracker

@Suite("LogExpenseIntent")
@MainActor
struct LogExpenseIntentTests {

    func makeContainer() throws -> ModelContainer {
        let schema = Schema([Expense.self, Category.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    @Test("ExpenseStore saves expense with correct title and amount")
    func storeCreatesExpense() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)

        let id = store.addExpense(title: "Taxi", amount: Decimal(18.75))
        let expense = container.mainContext.model(for: id) as? Expense

        #expect(expense?.title == "Taxi")
        #expect(expense?.amount == Decimal(string: "18.75"))
    }

    @Test("ExpenseStore links category correctly")
    func storeLinksCategory() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)

        store.seedDefaultCategories()
        let transport = store.category(named: "Transport")

        #expect(transport != nil)

        let id = store.addExpense(title: "Bus", amount: 2.50, category: transport)
        let expense = container.mainContext.model(for: id) as? Expense

        #expect(expense?.category?.name == "Transport")
    }
}
