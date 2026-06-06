import Testing
import Foundation
import SwiftData
@testable import expenseTracker

@Suite("ExpenseListViewModel")
@MainActor
struct ExpenseViewModelTests {

    func makeContainer() throws -> ModelContainer {
        let schema = Schema([Expense.self, Category.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    @Test("Groups expenses by date section key")
    func groupsByDate() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)
        let vm = ExpenseListViewModel(store: store)

        let today = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        let e1 = Expense(title: "Coffee", amount: 4.50, date: today)
        let e2 = Expense(title: "Lunch", amount: 12.00, date: yesterday)
        container.mainContext.insert(e1)
        container.mainContext.insert(e2)

        let grouped = vm.groupedExpenses(from: [e1, e2])
        #expect(grouped.count == 2)
        let keys = grouped.map(\.key)
        #expect(keys.contains("Today"))
        #expect(keys.contains("Yesterday"))
    }

    @Test("Filters by search text on title")
    func filterByTitle() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)
        let vm = ExpenseListViewModel(store: store)
        vm.searchText = "coffee"

        let e1 = Expense(title: "Coffee", amount: 4.50)
        let e2 = Expense(title: "Taxi", amount: 18.00)
        container.mainContext.insert(e1)
        container.mainContext.insert(e2)

        let grouped = vm.groupedExpenses(from: [e1, e2])
        let all = grouped.flatMap(\.value)
        #expect(all.count == 1)
        #expect(all[0].title == "Coffee")
    }

    @Test("Totals all expense amounts")
    func totalAmount() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)
        let vm = ExpenseListViewModel(store: store)

        let e1 = Expense(title: "A", amount: 10.00)
        let e2 = Expense(title: "B", amount: 5.50)
        container.mainContext.insert(e1)
        container.mainContext.insert(e2)

        let total = vm.totalAmount(from: [e1, e2])
        #expect(total == Decimal(string: "15.50"))
    }

    @Test("AddExpenseViewModel pre-fills form from ReceiptData")
    func addViewModelPrefillsFromReceipt() async throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)
        let ocrService = MockOCRService(returning: "STARBUCKS\nDate: 06/01/2026\nTotal 4.50")
        let vm = AddExpenseViewModel(store: store, ocrService: ocrService)
        let provider = MockImageProvider.fromBundle()

        await vm.processReceipt(from: provider, availableCategories: [])

        #expect(vm.title == "STARBUCKS")
        #expect(vm.amountText == "4.5")
    }

    @Test("AddExpenseViewModel sets OCR error on failure")
    func addViewModelSetsError() async throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)
        let ocrService = MockOCRService(throwing: .noTextFound)
        let vm = AddExpenseViewModel(store: store, ocrService: ocrService)
        let provider = MockImageProvider.fromBundle()

        await vm.processReceipt(from: provider, availableCategories: [])

        #expect(vm.ocrError != nil)
        #expect(vm.title.isEmpty)
    }

    @Test("ExpenseStore saves and retrieves expense by ID")
    func storeRoundTrip() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)

        let id = store.addExpense(title: "Groceries", amount: 42.50)
        let expense = container.mainContext.model(for: id) as? Expense
        #expect(expense?.title == "Groceries")
        #expect(expense?.amount == Decimal(string: "42.50"))
    }

    @Test("ExpenseStore delete removes expense")
    func storeDelete() throws {
        let container = try makeContainer()
        let store = ExpenseStore(context: container.mainContext)

        store.addExpense(title: "Coffee", amount: 4.50)

        let before = try container.mainContext.fetch(FetchDescriptor<Expense>())
        let id = try #require(before.first?.persistentModelID)

        store.deleteExpense(id: id)

        let after = try container.mainContext.fetch(FetchDescriptor<Expense>())
        #expect(after.isEmpty)
    }
}
