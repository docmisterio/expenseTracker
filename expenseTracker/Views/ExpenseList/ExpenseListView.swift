import SwiftUI
import SwiftData

struct ExpenseListView: View {

    @Environment(\.modelContext) private var context
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    @State private var viewModel: ExpenseListViewModel
    @State private var showingAddExpense = false
    @State private var router: AppRouter

    init(store: ExpenseStore, router: AppRouter) {
        _viewModel = State(initialValue: ExpenseListViewModel(store: store))
        _router = State(initialValue: router)
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            Group {
                if expenses.isEmpty {
                    EmptyStateView(
                        systemImage: "receipt",
                        title: "No Expenses",
                        message: "Tap + to add your first expense."
                    )
                } else {
                    expenseList
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddExpense = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("ET.ExpenseList.AddButton")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Picker("Period", selection: $viewModel.selectedPeriod) {
                        ForEach(ExpenseListViewModel.TimePeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search expenses")
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView(store: ExpenseStore(context: context))
            }
            .navigationDestination(for: Expense.self) { expense in
                ExpenseDetailView(expense: expense, store: ExpenseStore(context: context))
            }
        }
    }

    private var expenseList: some View {
        List {
            let grouped = viewModel.groupedExpenses(from: expenses)
            ForEach(grouped, id: \.key) { section in
                Section(header: sectionHeader(section.key, expenses: section.value)) {
                    ForEach(section.value) { expense in
                        NavigationLink(value: expense) {
                            ExpenseRowView(expense: expense)
                        }
                        .accessibilityIdentifier("ET.ExpenseList.Cell.\(expense.title)")
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.delete(expense: section.value[index])
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func sectionHeader(_ key: String, expenses: [Expense]) -> some View {
        HStack {
            Text(key)
                .accessibilityIdentifier("ET.ExpenseList.SectionHeader.\(key)")
            Spacer()
            Text(expenses.map(\.amount).reduce(0, +).formatted(.currency(code: "USD")))
                .foregroundStyle(.secondary)
                .font(.caption)
        }
    }
}
