import SwiftUI

/// Used for both adding a new budget entry and editing an existing one.
/// Pass `nil` for `entry` to add.
struct AddEditBudgetEntryView: View {
    @EnvironmentObject private var dataStore: DataStore
    @Environment(\.dismiss) private var dismiss

    let conventionId: UUID
    let entry: BudgetEntry?

    @State private var category: BudgetCategory
    @State private var description: String
    @State private var amountText: String
    @State private var date: Date

    init(conventionId: UUID, entry: BudgetEntry?) {
        self.conventionId = conventionId
        self.entry = entry
        _category = State(initialValue: entry?.category ?? .badge)
        _description = State(initialValue: entry?.description ?? "")
        _amountText = State(initialValue: entry.map { String(format: "%.2f", $0.amount) } ?? "")
        _date = State(initialValue: entry?.date ?? .now)
    }

    private var isEditing: Bool { entry != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Expense Details") {
                    Picker("Category", selection: $category) {
                        ForEach(BudgetCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.symbolName).tag(category)
                        }
                    }
                    TextField("Description", text: $description)
                    HStack {
                        Text("Amount")
                        Spacer()
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                if isEditing {
                    Section {
                        Button("Delete Expense", role: .destructive) {
                            if let entry {
                                dataStore.deleteBudgetEntry(entry)
                            }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Expense" : "Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(description.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let amount = Double(amountText) ?? 0

        if var existing = entry {
            existing.category = category
            existing.description = description
            existing.amount = amount
            existing.date = date
            dataStore.updateBudgetEntry(existing)
        } else {
            let newEntry = BudgetEntry(
                conventionId: conventionId,
                category: category,
                description: description,
                amount: amount,
                date: date
            )
            dataStore.addBudgetEntry(newEntry)
        }

        dismiss()
    }
}

#Preview {
    AddEditBudgetEntryView(conventionId: UUID(), entry: nil)
        .environmentObject(DataStore())
}
