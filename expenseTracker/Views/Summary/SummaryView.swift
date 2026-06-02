import SwiftUI
import SwiftData
import Charts

struct SummaryView: View {

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var viewModel = SummaryViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    periodPicker

                    totalCard

                    SpendingByCategoryChart(
                        data: viewModel.spendByCategory(from: expenses)
                    )
                    .frame(height: 260)
                    .padding(.horizontal)

                    SpendingOverTimeChart(
                        data: viewModel.dailySpend(from: expenses)
                    )
                    .frame(height: 200)
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Summary")
        }
    }

    private var periodPicker: some View {
        Picker("Period", selection: $viewModel.selectedPeriod) {
            ForEach(SummaryViewModel.SummaryPeriod.allCases) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .accessibilityIdentifier("ET.Summary.PeriodControl")
    }

    private var totalCard: some View {
        VStack(spacing: 4) {
            Text("Total Spent")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(viewModel.totalSpend(from: expenses).formatted(.currency(code: "USD")))
                .font(.largeTitle.bold())
                .accessibilityIdentifier("ET.Summary.TotalAmountLabel")
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}
