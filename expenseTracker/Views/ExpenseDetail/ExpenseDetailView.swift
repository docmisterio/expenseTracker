import SwiftUI

struct ExpenseDetailView: View {

    let expense: Expense
    @State private var viewModel: ExpenseDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(expense: Expense, store: ExpenseStore) {
        self.expense = expense
        _viewModel = State(initialValue: ExpenseDetailViewModel(store: store))
    }

    var body: some View {
        Group {
            if viewModel.isEditing {
                ExpenseEditForm(expense: expense, viewModel: viewModel)
            } else {
                detailContent
            }
        }
        .navigationTitle(expense.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.isEditing {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.cancelEditing() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.saveEdits(to: expense)
                        dismiss()
                    }
                    .accessibilityIdentifier("ET.ExpenseDetail.SaveButton")
                }
            } else {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { viewModel.beginEditing(expense: expense) }
                        .accessibilityIdentifier("ET.ExpenseDetail.EditButton")
                }
            }
        }
    }

    private var detailContent: some View {
        List {
            Section {
                LabeledContent("Amount") {
                    Text(expense.amount.formatted(.currency(code: "USD")))
                        .accessibilityIdentifier("ET.ExpenseDetail.AmountLabel")
                }
                LabeledContent("Date") {
                    Text(expense.date.formatted(date: .long, time: .omitted))
                }
                if let category = expense.category {
                    LabeledContent("Category") {
                        Label(category.name, systemImage: category.symbolName)
                            .accessibilityIdentifier("ET.ExpenseDetail.CategoryLabel")
                    }
                }
            }

            if !expense.notes.isEmpty {
                Section("Notes") {
                    Text(expense.notes)
                }
            }

            if let imageData = expense.receiptImageData,
               let image = UIImage(data: imageData) {
                Section("Receipt") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .accessibilityIdentifier("ET.ExpenseDetail.ReceiptThumbnail")
                }
            }

            Section {
                Button("Delete Expense", role: .destructive) {
                    viewModel.delete(expense: expense)
                    dismiss()
                }
                .accessibilityIdentifier("ET.ExpenseDetail.DeleteButton")
            }
        }
    }
}
