import SwiftUI
import SwiftData

struct AddExpenseView: View {

    @Environment(\.dismiss) private var dismiss
    @Query private var categories: [Category]

    @State private var viewModel: AddExpenseViewModel
    @State private var showingScanner = false

    init(store: ExpenseStore) {
        _viewModel = State(initialValue: AddExpenseViewModel(
            store: store,
            ocrService: VisionOCRService(),
            categorizer: AppEnvironment.categorizer
        ))
    }

    var body: some View {
        NavigationStack {
            AddExpenseForm(viewModel: viewModel, categories: categories)
                .navigationTitle("Add Expense")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                            .accessibilityIdentifier("ET.AddExpense.CancelButton")
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            viewModel.save()
                            dismiss()
                        }
                        .disabled(!viewModel.canSave)
                        .accessibilityIdentifier("ET.AddExpense.SaveButton")
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .bottomBar) {
                        Button {
                            showingScanner = true
                        } label: {
                            Label("Scan Receipt", systemImage: "camera.viewfinder")
                        }
                        .accessibilityIdentifier("ET.AddExpense.ScanReceiptButton")
                    }
                }
                .sheet(isPresented: $showingScanner) {
                    ReceiptScannerView { provider in
                        showingScanner = false
                        Task {
                            await viewModel.processReceipt(from: provider, availableCategories: categories)
                        }
                    }
                }
                .overlay {
                    if viewModel.isProcessingOCR {
                        ZStack {
                            Color.black.opacity(0.3).ignoresSafeArea()
                            VStack(spacing: 12) {
                                ProgressView()
                                Text("Reading receipt…")
                                    .foregroundStyle(.white)
                            }
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
        }
    }
}
