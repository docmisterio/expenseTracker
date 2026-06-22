import SwiftUI

// Extracted at file scope so the test target can call it directly via @testable import.
func tipTotal(base: Decimal, percent: Int) -> String {
    let tip = base * Decimal(percent) / 100
    let total = base + tip
    return String(format: "%.2f", NSDecimalNumber(decimal: total).doubleValue)
}

struct AmountTextField: View {

    @Binding var text: String
    @State private var showingTipPicker = false

    private var hasValidAmount: Bool {
        guard let value = Decimal(string: text), value > 0 else { return false }
        return true
    }

    var body: some View {
        HStack {
            Text("$")
                .foregroundStyle(.secondary)
            TextField("0.00", text: $text)
                .keyboardType(.decimalPad)
                .monospacedDigit()
                .accessibilityIdentifier("ET.AddExpense.AmountField")

            if hasValidAmount {
                Button {
                    showingTipPicker = true
                } label: {
                    Label("Tip", systemImage: "percent")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.tint.opacity(0.12))
                        .foregroundStyle(.tint)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .accessibilityIdentifier("ET.AddExpense.TipButton")
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: hasValidAmount)
        .sheet(isPresented: $showingTipPicker) {
            TipPickerSheet(amountText: $text)
                .presentationDetents([.height(340)])
                .presentationDragIndicator(.visible)
        }
    }
}

private struct TipPickerSheet: View {

    @Binding var amountText: String
    @Environment(\.dismiss) private var dismiss

    private let percentages = [10, 15, 18, 20, 25]

    private var baseAmount: Decimal? {
        guard let value = Decimal(string: amountText), value > 0 else { return nil }
        return value
    }

    var body: some View {
        NavigationStack {
            List(percentages, id: \.self) { percent in
                Button {
                    applyTip(percent: percent)
                    dismiss()
                } label: {
                    HStack {
                        Text("\(percent)%")
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        Spacer()
                        if let base = baseAmount {
                            let tip = base * Decimal(percent) / 100
                            Text("+ \(tip.formatted(.currency(code: "USD")))")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ET.TipPicker.\(percent)Percent")
            }
            .navigationTitle("Add Tip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("ET.TipPicker.CancelButton")
                }
            }
        }
    }

    private func applyTip(percent: Int) {
        guard let base = baseAmount else { return }
        amountText = tipTotal(base: base, percent: percent)
    }
}
