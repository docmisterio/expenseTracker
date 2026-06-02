import SwiftUI
import Charts

struct SpendingByCategoryChart: View {

    let data: [SummaryViewModel.CategorySpend]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("By Category")
                .font(.headline)

            if data.isEmpty {
                ContentUnavailableView("No Data", systemImage: "chart.pie")
            } else {
                Chart(data) { item in
                    SectorMark(
                        angle: .value("Amount", NSDecimalNumber(decimal: item.total).doubleValue),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", item.name))
                    .cornerRadius(4)
                }
                .accessibilityIdentifier("ET.Summary.ByCategoryChart")
                .chartLegend(position: .bottom, alignment: .leading)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
