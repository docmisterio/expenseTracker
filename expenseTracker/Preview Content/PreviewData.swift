import Foundation
import SwiftData

enum PreviewData {
    @MainActor
    static var container: ModelContainer = {
        let schema = Schema([Expense.self, Category.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        seed(into: container.mainContext)
        return container
    }()

    @MainActor
    private static func seed(into context: ModelContext) {
        let food = Category(name: "Food & Drink", colorHex: "#FF6B6B", symbolName: "fork.knife")
        let transport = Category(name: "Transport", colorHex: "#4ECDC4", symbolName: "car.fill")
        context.insert(food)
        context.insert(transport)

        let expenses: [(String, Decimal, Category)] = [
            ("Coffee", 4.50, food),
            ("Uber", 18.75, transport),
            ("Lunch", 14.20, food),
            ("Grocery run", 62.40, food),
        ]

        for (title, amount, category) in expenses {
            context.insert(Expense(title: title, amount: amount, category: category))
        }

        try? context.save()
    }

    @MainActor
    static var sampleExpense: Expense {
        Expense(title: "Coffee", amount: 4.50)
    }
}
