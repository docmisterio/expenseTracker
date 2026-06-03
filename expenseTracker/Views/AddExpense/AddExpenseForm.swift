import SwiftUI

struct AddExpenseForm: View {

    @Bindable var viewModel: AddExpenseViewModel
    let categories: [Category]
    @Binding var showingScanner: Bool

    var body: some View {
        Form {
            Section {
                Button {
                    showingScanner = true
                } label: {
                    Label("Scan Receipt", systemImage: "camera.viewfinder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("ET.AddExpense.ScanReceiptButton")
            }

            Section("Details") {
                TextField("Title", text: $viewModel.title)
                    .accessibilityIdentifier("ET.AddExpense.TitleField")

                AmountTextField(text: $viewModel.amountText)

                DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                    .accessibilityIdentifier("ET.AddExpense.DatePicker")
            }

            Section("Category") {
                Picker("Category", selection: $viewModel.selectedCategory) {
                    Text("None").tag(Optional<Category>.none)
                    ForEach(categories) { category in
                        Label(category.name, systemImage: category.symbolName)
                            .tag(Optional(category))
                    }
                }
                .accessibilityIdentifier("ET.AddExpense.CategoryPicker")

                if let suggestion = viewModel.suggestedCategory {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.purple)
                        Text("AI suggested: \(suggestion)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Notes") {
                TextEditor(text: $viewModel.notes)
                    .frame(minHeight: 80)
                    .accessibilityIdentifier("ET.AddExpense.NotesField")
            }

            if let errorMessage = viewModel.ocrError {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
        }
    }
}
