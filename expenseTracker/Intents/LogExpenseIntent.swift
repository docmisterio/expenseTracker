import AppIntents
import SwiftData
import Foundation

struct LogExpenseIntent: AppIntent {

    static var title: LocalizedStringResource = "Log Expense"
    static var description = IntentDescription("Add a new expense to your tracker.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Title", description: "What did you spend money on?")
    var title: String

    @Parameter(title: "Amount", description: "How much did you spend?")
    var amount: Double

    @Parameter(title: "Category", description: "Which category does this fall under?", optionsProvider: CategoryOptionsProvider())
    var category: CategoryEntity?

    func perform() async throws -> some IntentResult & ReturnsValue<ExpenseEntity> {
        let container = try ModelContainer(for: Expense.self, Category.self)
        let context = ModelContext(container)
        let store = await ExpenseStore(context: context)

        var categoryModel: Category? = nil
        if let selectedCategory = category {
            categoryModel = await store.category(named: selectedCategory.name)
        }

        let id = await store.addExpense(
            title: title,
            amount: Decimal(amount),
            category: categoryModel
        )

        // Re-fetch to build the entity
        guard let expense = await context.model(for: id) as? Expense else {
            throw $title.needsValueError("Could not save the expense.")
        }

        return .result(value: ExpenseEntity(expense: expense))
    }
}

struct CategoryOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [CategoryEntity] {
        let container = try ModelContainer(for: Category.self)
        let context = ModelContext(container)
        let categories = try context.fetch(FetchDescriptor<Category>())
        return categories.map { CategoryEntity(id: $0.id, name: $0.name) }
    }
}
