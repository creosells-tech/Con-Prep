import SwiftUI

struct BudgetView: View {
    @EnvironmentObject private var dataStore: DataStore
    let convention: Convention

    @State private var isShowingAddEntry = false
    @State private var entryToEdit: BudgetEntry?

    private var entries: [BudgetEntry] {
        dataStore.budgetEntries(for: convention.id)
    }

    private var totalSpent: Double {
        dataStore.totalSpent(for: convention.id)
    }

    private var progress: Double {
        guard convention.budgetTotal > 0 else { return 0 }
        return min(totalSpent / convention.budgetTotal, 1)
    }

    private var isOverBudget: Bool {
        totalSpent > convention.budgetTotal
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(totalSpent, format: .currency(code: "USD"))
                                .font(.title2.bold())
                                .foregroundStyle(isOverBudget ? .red : .primary)
                            Text("of \(convention.budgetTotal, format: .currency(code: "USD"))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        ProgressView(value: progress)
                            .tint(isOverBudget ? .red : .accentColor)
                        if isOverBudget {
                            Label("Over budget", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if !entries.isEmpty {
                    Section("Spend by Category") {
                        CategoryChartView(data: dataStore.spentByCategory(for: convention.id))
                    }
                }

                Section("Expenses") {
                    if entries.isEmpty {
                        Text("No expenses logged yet. Tap + to add one.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(entries) { entry in
                            Button {
                                entryToEdit = entry
                            } label: {
                                BudgetEntryRow(entry: entry)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                dataStore.deleteBudgetEntry(entries[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("Budget")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingAddEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddEntry) {
                AddEditBudgetEntryView(conventionId: convention.id, entry: nil)
            }
            .sheet(item: $entryToEdit) { entry in
                AddEditBudgetEntryView(conventionId: convention.id, entry: entry)
            }
        }
    }
}

private struct BudgetEntryRow: View {
    let entry: BudgetEntry

    var body: some View {
        HStack {
            Image(systemName: entry.category.symbolName)
                .foregroundStyle(entry.category.color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.description)
                    .foregroundStyle(.primary)
                Text(entry.date, format: .dateTime.month().day().year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(entry.amount, format: .currency(code: "USD"))
                .font(.subheadline.weight(.semibold))
        }
    }
}

#Preview {
    BudgetView(convention: Convention(
        name: "Anime Expo",
        startDate: .now,
        endDate: .now.addingTimeInterval(86400 * 3),
        location: "Los Angeles, CA",
        budgetTotal: 500
    ))
    .environmentObject(DataStore())
}
