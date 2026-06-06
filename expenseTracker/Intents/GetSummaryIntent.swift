import AppIntents
import SwiftData
import Foundation

enum SummaryPeriod: String, AppEnum {
    case week = "Week"
    case month = "Month"
    case year = "Year"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Period"
    static var caseDisplayRepresentations: [SummaryPeriod: DisplayRepresentation] = [
        .week:  "This Week",
        .month: "This Month",
        .year:  "This Year",
    ]
}

struct GetSummaryIntent: AppIntent {

    static var title: LocalizedStringResource = "Get Spending Summary"
    static var description = IntentDescription("Check how much you've spent in a given period.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Period", default: .month)
    var period: SummaryPeriod

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: Expense.self)
        let context = ModelContext(container)
        let expenses = try context.fetch(FetchDescriptor<Expense>())

        let calendar = Calendar.current
        let now = Date.now
        let filtered: [Expense]

        switch period {
        case .week:
            let cutoff = calendar.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
            filtered = expenses.filter { $0.date >= cutoff }
        case .month:
            filtered = expenses.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        case .year:
            filtered = expenses.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .year) }
        }

        let total = filtered.map(\.amount).reduce(0, +)
        let periodLabel = period.rawValue.lowercased()
        let summary = "You spent \(await total.currencyString()) \(periodLabel == "week" ? "this week" : "this \(periodLabel)")."

        return .result(dialog: IntentDialog(stringLiteral: summary))
    }
}
