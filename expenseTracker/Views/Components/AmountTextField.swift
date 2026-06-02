import SwiftUI

struct AmountTextField: View {

    @Binding var text: String

    var body: some View {
        HStack {
            Text("$")
                .foregroundStyle(.secondary)
            TextField("0.00", text: $text)
                .keyboardType(.decimalPad)
                .monospacedDigit()
                .accessibilityIdentifier("ET.AddExpense.AmountField")
        }
    }
}
