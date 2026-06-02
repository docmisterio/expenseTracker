import AppIntents

struct ExpenseShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogExpenseIntent(),
            phrases: [
                "Log expense in \(.applicationName)",
                "Add \(.applicationName) expense",
                "Track spending in \(.applicationName)"
            ],
            shortTitle: "Log Expense",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: GetSummaryIntent(),
            phrases: [
                "Show my \(.applicationName) summary",
                "How much did I spend in \(.applicationName)"
            ],
            shortTitle: "Spending Summary",
            systemImageName: "chart.pie"
        )
    }
}
