import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class ExpenseListViewModel {

    var searchText: String = ""
    var selectedPeriod: TimePeriod = .all

    enum TimePeriod: String, CaseIterable {
        case all = "All"
        case thisMonth = "This Month"
        case lastMonth = "Last Month"
        case thisYear = "This Year"
    }

    private let store: ExpenseStore

    init(store: ExpenseStore) {
        self.store = store
    }

    func groupedExpenses(from expenses: [Expense]) -> [(key: String, value: [Expense])] {
        let filtered = filter(expenses)
        let grouped = Dictionary(grouping: filtered) { Date.sectionKey(for: $0.date) }
        return grouped.sorted { lhs, rhs in
            // Sort section keys descending (most recent first)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let lDate = formatter.date(from: lhs.key) ?? .distantPast
            let rDate = formatter.date(from: rhs.key) ?? .distantPast
            return lDate > rDate
        }
    }

    func totalAmount(from expenses: [Expense]) -> Decimal {
        filter(expenses).map(\.amount).reduce(0, +)
    }

    func delete(expense: Expense) {
        store.deleteExpense(id: expense.persistentModelID)
    }

    private func filter(_ expenses: [Expense]) -> [Expense] {
        var result = expenses

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.category?.name.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }

        let calendar = Calendar.current
        let now = Date.now

        switch selectedPeriod {
        case .all:
            break
        case .thisMonth:
            result = result.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        case .lastMonth:
            guard let lastMonth = calendar.date(byAdding: .month, value: -1, to: now) else { break }
            result = result.filter { calendar.isDate($0.date, equalTo: lastMonth, toGranularity: .month) }
        case .thisYear:
            result = result.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .year) }
        }

        return result.sorted { $0.date > $1.date }
    }
}
