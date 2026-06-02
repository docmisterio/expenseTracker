import SwiftUI
import SwiftData

@main
struct expenseTrackerApp: App {

    let container: ModelContainer

    init() {
        let schema = Schema([Expense.self, Category.self])
        let isInMemory = ProcessInfo.processInfo.arguments.contains("--in-memory-store")
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: isInMemory)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("ModelContainer could not be created: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(container)
                .task {
                    await seedCategoriesIfNeeded()
                }
        }
    }

    @MainActor
    private func seedCategoriesIfNeeded() {
        let store = ExpenseStore(context: container.mainContext)
        store.seedDefaultCategories()
    }
}

/// Top-level tab view.
struct RootView: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            Tab("Expenses", systemImage: "list.bullet.rectangle") {
                ExpenseListView(
                    store: ExpenseStore(context: context),
                    router: AppRouter()
                )
            }
            Tab("Summary", systemImage: "chart.pie") {
                SummaryView()
            }
            .accessibilityIdentifier("ET.TabBar.Summary")
        }
    }
}
