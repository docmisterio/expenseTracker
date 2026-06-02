import SwiftUI
import SwiftData

struct ExpenseEditForm: View {

    let expense: Expense
    @Bindable var viewModel: ExpenseDetailViewModel
    @Query private var categories: [Category]

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $viewModel.editTitle)
                AmountTextField(text: $viewModel.editAmountText)
                DatePicker("Date", selection: $viewModel.editDate, displayedComponents: .date)
            }
            Section("Category") {
                Picker("Category", selection: $viewModel.editCategory) {
                    Text("None").tag(Optional<Category>.none)
                    ForEach(categories) { cat in
                        Label(cat.name, systemImage: cat.symbolName).tag(Optional(cat))
                    }
                }
            }
            Section("Notes") {
                TextEditor(text: $viewModel.editNotes)
                    .frame(minHeight: 80)
            }
        }
    }
}
