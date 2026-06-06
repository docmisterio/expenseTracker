import SwiftUI

struct ExpenseRowView: View {

    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            CategoryBadge(category: expense.category)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(.body)
                    .lineLimit(1)
                    .accessibilityIdentifier("ET.ExpenseList.CellTitle.\(expense.title)")
                if let category = expense.category {
                    Text(category.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(expense.amount.formatted(.currency(code: "USD")))
                .font(.body.monospacedDigit())
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 2)
    }
}
