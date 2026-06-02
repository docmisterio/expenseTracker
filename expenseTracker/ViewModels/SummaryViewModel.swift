import Foundation
import Observation

@Observable
@MainActor
final class SummaryViewModel {

    var selectedPeriod: SummaryPeriod = .month

    enum SummaryPeriod: String, CaseIterable, Identifiable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
        var id: String { rawValue }
    }

    struct CategorySpend: Identifiable {
        let id: UUID
        let name: String
        let colorHex: String
        let symbolName: String
        let total: Decimal
    }

    struct DailySpend: Identifiable {
        let id: UUID = UUID()
        let date: Date
        let total: Decimal
    }

    func spendByCategory(from expenses: [Expense]) -> [CategorySpend] {
        let filtered = filter(expenses)
        let grouped = Dictionary(grouping: filtered) { $0.category?.id ?? UUID(uuidString: "00000000-0000-0000-0000-000000000000")! }
        return grouped.compactMap { _, exps -> CategorySpend? in
            guard let first = exps.first else { return nil }
            return CategorySpend(
                id: first.category?.id ?? UUID(),
                name: first.category?.name ?? "Uncategorized",
                colorHex: first.category?.colorHex ?? "#B0B0B0",
                symbolName: first.category?.symbolName ?? "questionmark.circle",
                total: exps.map(\.amount).reduce(0, +)
            )
        }.sorted { $0.total > $1.total }
    }

    func dailySpend(from expenses: [Expense]) -> [DailySpend] {
        let filtered = filter(expenses)
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filtered) {
            calendar.startOfDay(for: $0.date)
        }
        return grouped.map { date, exps in
            DailySpend(date: date, total: exps.map(\.amount).reduce(0, +))
        }.sorted { $0.date < $1.date }
    }

    func totalSpend(from expenses: [Expense]) -> Decimal {
        filter(expenses).map(\.amount).reduce(0, +)
    }

    private func filter(_ expenses: [Expense]) -> [Expense] {
        let calendar = Calendar.current
        let now = Date.now
        switch selectedPeriod {
        case .week:
            let start = calendar.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
            return expenses.filter { $0.date >= start }
        case .month:
            return expenses.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        case .year:
            return expenses.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .year) }
        }
    }
}
