import SwiftUI
import Charts

struct SpendingOverTimeChart: View {

    let data: [SummaryViewModel.DailySpend]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Over Time")
                .font(.headline)

            if data.isEmpty {
                ContentUnavailableView("No Data", systemImage: "chart.line.uptrend.xyaxis")
            } else {
                Chart(data) { item in
                    LineMark(
                        x: .value("Date", item.date),
                        y: .value("Amount", (item.total as NSDecimalNumber).doubleValue)
                    )
                    .interpolationMethod(.catmullRom)
                    AreaMark(
                        x: .value("Date", item.date),
                        y: .value("Amount", (item.total as NSDecimalNumber).doubleValue)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(.blue.opacity(0.15))
                }
                .accessibilityIdentifier("ET.Summary.OverTimeChart")
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 5)) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.month().day())
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
